#!/usr/bin/env bash
# Show asterisks while typing the sudo password, and let the Caelestia VPN
# toggle switch the Tailscale exit node without one.

step "sudo"

# A syntax error in a sudoers drop-in can lock sudo out, so check before installing.
visudo -cf "${DOTFILES}/system/sudoers-pwfeedback" >/dev/null || die "system/sudoers-pwfeedback is not valid sudoers syntax"
sudo install -o root -g root -m 0440 "${DOTFILES}/system/sudoers-pwfeedback" /etc/sudoers.d/pwfeedback
info "installed /etc/sudoers.d/pwfeedback"

visudo -cf "${DOTFILES}/system/sudoers-tailscale-exit-node" >/dev/null || die "system/sudoers-tailscale-exit-node is not valid sudoers syntax"
sudo install -o root -g root -m 0440 "${DOTFILES}/system/sudoers-tailscale-exit-node" /etc/sudoers.d/tailscale-exit-node
info "installed /etc/sudoers.d/tailscale-exit-node"
