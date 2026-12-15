#!/usr/bin/env bash
# Key-only OpenSSH server, reached over Tailscale and the LAN.

step "sshd"

# Host keys are otherwise created on first start, which is after the check below.
sudo ssh-keygen -A
sudo install -o root -g root -m 0644 "${DOTFILES}/system/sshd-hardening.conf" /etc/ssh/sshd_config.d/10-hardening.conf
# A bad drop-in would stop sshd from starting, so validate before enabling.
if ! sudo sshd -t; then
    sudo rm -f /etc/ssh/sshd_config.d/10-hardening.conf
    die "sshd -t rejected system/sshd-hardening.conf"
fi
install -d -m 700 "${HOME}/.ssh"
touch "${HOME}/.ssh/authorized_keys"
chmod 600 "${HOME}/.ssh/authorized_keys"
sudo install -o root -g root -m 0644 "${DOTFILES}/system/1password-ssh-auth-sock.sh" /etc/profile.d/1password-ssh-auth-sock.sh
sudo systemctl enable --now sshd
sudo systemctl reload sshd
info "sshd running; add each client's public key to ~/.ssh/authorized_keys"

# Wake-on-LAN, so sector-7 can wake or power on this machine from away. The
# BIOS settings it also needs are in the homelab repo's docs/remote-wake.md.
while IFS=: read -r name type; do
    [ "$type" = "802-3-ethernet" ] || continue
    sudo nmcli connection modify "$name" 802-3-ethernet.wake-on-lan magic
    info "wake-on-lan magic on $name"
done < <(nmcli -t -f NAME,TYPE connection show)
