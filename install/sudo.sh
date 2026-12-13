#!/usr/bin/env bash
# Show asterisks while typing the sudo password.

step "sudo"

# A syntax error in a sudoers drop-in can lock sudo out, so check before installing.
visudo -cf "${DOTFILES}/system/sudoers-pwfeedback" >/dev/null || die "system/sudoers-pwfeedback is not valid sudoers syntax"
sudo install -o root -g root -m 0440 "${DOTFILES}/system/sudoers-pwfeedback" /etc/sudoers.d/pwfeedback
info "installed /etc/sudoers.d/pwfeedback"
