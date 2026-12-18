# Plain zsh. Plugins come from pacman, the prompt from starship.

# Completion
fpath=("$ZDOTDIR/completions" /usr/share/zsh/site-functions ~/.stripe $fpath)
autoload -Uz compinit
compinit -i -d "$ZDOTDIR/.zcompdump"
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# History
HISTFILE="$ZDOTDIR/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks
setopt auto_cd interactive_comments

# Keys
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^ ' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^W' backward-kill-word

# Plugins
[[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] &&
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] &&
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
bindkey '^Y' autosuggest-accept

# Tools
command -v starship >/dev/null && eval "$(starship init zsh)"
command -v zoxide >/dev/null && eval "$(zoxide init zsh --cmd cd)"
command -v fzf >/dev/null && source <(fzf --zsh)
[[ -r ~/Scripts/fzf-git.sh ]] && source ~/Scripts/fzf-git.sh
command -v fnm >/dev/null && eval "$(fnm env --use-on-cd --version-file-strategy=recursive --shell zsh)"

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv >/dev/null; then
    eval "$(pyenv init - zsh)"
    eval "$(pyenv virtualenv-init -)"
fi
export VIRTUAL_ENV_DISABLE_PROMPT=1

export PNPM_HOME="$HOME/.local/share/pnpm"
export BUN_INSTALL="$HOME/.bun"
[[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"
path=("$PNPM_HOME" "$BUN_INSTALL/bin" "$HOME/.local/bin" "$HOME/.local/share/bob/nvim-bin" "$HOME/.devcontainers/bin" $path)
typeset -U path

# Environment
export EDITOR='nvim'
export SUDO_ASKPASS="$HOME/.local/bin/sudo-askpass"
if [[ -n $SSH_CONNECTION ]]; then
  # Over SSH, use the client's forwarded agent through a fixed symlink, so tmux panes survive a reattach.
  # sshd names the forwarded socket after its session pid, so find it even if a login script overwrote SSH_AUTH_SOCK.
  _fwd_socks=(~/.ssh/agent/s.*.sshd.$PPID.*(N=))
  if (( $#_fwd_socks )); then
    ln -sf $_fwd_socks[1] ~/.ssh/agent.sock
  elif [[ -S $SSH_AUTH_SOCK && $SSH_AUTH_SOCK != $HOME/.ssh/agent.sock && $SSH_AUTH_SOCK != $HOME/.1password/agent.sock ]]; then
    ln -sf $SSH_AUTH_SOCK ~/.ssh/agent.sock
  fi
  unset _fwd_socks
  export SSH_AUTH_SOCK=~/.ssh/agent.sock
  # Prefer the configured signing key when the agent holds it (a forwarded 1Password has several keys).
  _signing_key=$(git config --global --includes --get user.signingkey)
  { ssh-add -L 2>/dev/null | grep -F -m1 "${_signing_key:-^}" || ssh-add -L 2>/dev/null | head -n1 } >| ~/.ssh/agent.pub.tmp
  [[ -s ~/.ssh/agent.pub.tmp ]] && mv ~/.ssh/agent.pub.tmp ~/.ssh/agent.pub
  unset _signing_key
  # Sign commits with the forwarded key instead of 1Password, which would prompt on the desktop.
  export GIT_CONFIG_COUNT=2
  export GIT_CONFIG_KEY_0=gpg.ssh.program GIT_CONFIG_VALUE_0=ssh-keygen
  export GIT_CONFIG_KEY_1=user.signingkey GIT_CONFIG_VALUE_1=~/.ssh/agent.pub
else
  export SSH_AUTH_SOCK=~/.1password/agent.sock
fi
export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"

_fzf_compgen_path() { fd --hidden --exclude .git . "$1"; }
_fzf_compgen_dir() { fd --type=d --hidden --exclude .git . "$1"; }

# Secrets, never committed
[[ -f "$ZDOTDIR/.env" ]] && source "$ZDOTDIR/.env"

# Aliases
aurhelper='yay'
alias l='eza -lh --icons=auto'
alias ls='eza -1 --icons=auto'
alias ll='eza -lha --icons=auto --sort=name --group-directories-first'
alias lt='eza --icons=auto --tree'
alias in='$aurhelper -S --needed'
alias un='$aurhelper -Rns'
alias up='$aurhelper -Syu'
alias pl='$aurhelper -Qs'
alias pa='$aurhelper -Ss'
alias pc='$aurhelper -Sc'
alias po='$aurhelper -Qtdq | $aurhelper -Rns -'
alias r='source $ZDOTDIR/.zshrc'
alias x='clear'
alias q='exit'
alias vim='nvim'
alias config='nvim ~/dotfiles'
alias zshconfig='nvim $ZDOTDIR/.zshrc'
alias t='tmux new-session -A -s'
alias repos='cd ~/repos'
alias ch='cd ~/claude-home/ && claude'
alias mkdir='mkdir -p'
alias pkexec='pkexec '
alias pip='pyenv exec pip'
alias python='pyenv exec python'
alias ds='systemctl start docker'
alias ld='sudo lazydocker'
alias ghd='gh-dash'
alias a='git add .'
alias s='git status -s'
alias c='git commit'
alias g='git log --oneline --graph --decorate'
alias gl='git log --oneline --decorate --reverse'
alias gd='git branch --no-color | fzf -m | xargs -I {} git branch -D {}'
alias gcane='git commit --amend --no-edit'
alias agcane='a && git commit --amend --no-edit'
alias gpf='git push --force-with-lease'
alias gch='git checkout HEAD'
alias undogit='git reset --soft HEAD~1'
alias unstage='git restore --staged .'
alias cleanbranches='git branch --merged | grep -Ev "(^\*|^\+|master|main|staging|dev)" | xargs --no-run-if-empty git branch -d'
alias cleantsconfig="sed -i -r '/^[ \t]*\//d; /^[[:space:]]*$/d; s/\/\*(.*?)\*\///g; s/[[:blank:]]+$//' tsconfig.json"
alias gwa='git worktree add'
alias gwl='git worktree list'
alias gwr='git worktree remove'
alias ck_ngrok='ngrok http --url=oryx-whole-bobcat.ngrok-free.app 6969'
alias wkeys='wshowkeys -F "JetbrainsMono Nerd Font" -a bottom -a right &'
alias killwkeys='pkill wshowkeys'
# Input wakes every monitor from DPMS, so input wake is off while the Edge is off.
alias xedge_on="hyprctl dispatch 'hl.dsp.dpms({ action = \"on\", monitor = \"HDMI-A-1\" })' >/dev/null && hyprctl eval 'hl.config({ misc = { key_press_enables_dpms = true, mouse_move_enables_dpms = true } })'"
alias xedge_off="hyprctl eval 'hl.config({ misc = { key_press_enables_dpms = false, mouse_move_enables_dpms = false } })' >/dev/null && hyprctl dispatch 'hl.dsp.dpms({ action = \"off\", monitor = \"HDMI-A-1\" })'"
alias mv_stl='mv --verbose --force ~/Downloads/*.{stl,3mf} ~/Documents/3d\ prints/'
alias dot='cd ~/dotfiles && nvim .'
alias dotc='cd ~/dotfiles && claude --model opus'
alias sector-7='ssh sector-7'
alias sector-7-local='ssh sector-7-local'

# Functions
function docker_close() {
  sudo sh -c 'docker stop $(docker ps -a -q)'
}

function gwc() {
    local selected_worktree=$(git worktree list | fzf --height 40% --reverse --header "Select Git Worktree" | awk '{print $1}')

    # 3. If a selection was made (not escaped/cancelled), cd into it
    if [ -n "$selected_worktree" ]; then
        cd "$selected_worktree" || return
        echo "Switched to: $(pwd)"
    else
        echo "No worktree selected."
    fi
}

function printer() {
  sudo systemctl start cups ipp-usb
}

function venv() {
  DIR=$(basename "$PWD")
  pyenv virtualenv $DIR
  pyenv activate $DIR
}

function activate() {
  DIR=$(basename "$PWD")
  pyenv activate $DIR
}

function y() {
    local lastdir="${XDG_STATE_HOME:-$HOME/.local/state}/superfile/lastdir"
    command spf "$@"
    [[ -f "$lastdir" ]] && { . "$lastdir"; rm -f -- "$lastdir"; }
}

function nowplaying() {
  echo "[$(playerctl metadata xesam:title)]($(playerctl metadata xesam:url))"
}

function np() {
  playerctl metadata xesam:title
}

function npl() {
  playerctl metadata xesam:url
}

function cheatsh() {
    curl cheat.sh/"$1"
}

# Searchable cheat sheet of zsh and ghostty keybinds, on ctrl+/
function _keys_hint_list() {
    setopt localoptions extendedglob
    local -A named=(
        '^[[A' Up '^[[B' Down '^[[C' Right '^[[D' Left
        '^[OA' Up '^[OB' Down '^[OC' Right '^[OD' Left
        '^[[1;5C' Ctrl+Right '^[[1;5D' Ctrl+Left '^[[1;3C' Alt+Right '^[[1;3D' Alt+Left
        '^[[H' Home '^[[F' End '^[[3~' Delete '^[[Z' Shift+Tab
        '^I' Tab '^M' Enter '^J' Enter '^?' Backspace '^@' Ctrl+Space '^_' Ctrl+/ '^[' Esc
    )
    local line key widget
    bindkey | while read -r line; do
        [[ $line == *'"-"'* ]] && continue
        widget=${line##* }
        key=${${line% *}:1:-1}
        [[ $widget == (self-insert*|digit-argument|neg-argument|bracketed-paste|undefined-key) ]] && continue
        if [[ -n ${named[$key]} ]]; then
            key=${named[$key]}
        elif [[ $key == '^[['* || $key == '^[O'* ]]; then
            continue
        else
            key=${key//'^['/Alt+}
            key=${key//'^?'/Backspace }
            key=${key//(#b)\^(?)/Ctrl+${match[1]} }
            key=${key% }
            [[ $key == *+ ]] && key+=Space
        fi
        print -r -- "zsh"$'\t'"$key"$'\t'"$widget"
    done
    if command -v ghostty >/dev/null; then
        ghostty +list-keybinds 2>/dev/null | while read -r line; do
            [[ $line =~ '^keybind = (.+)=([^=]+)$' ]] &&
                print -r -- "ghostty"$'\t'"${match[1]}"$'\t'"${match[2]}"
        done
    fi
}

function keys-hint-widget() {
    _keys_hint_list | column -t -s $'\t' |
        fzf --height 60% --reverse --prompt 'Keys ' --header 'zsh and ghostty keybinds' >/dev/null
    zle reset-prompt
}
zle -N keys-hint-widget
bindkey '^_' keys-hint-widget

# Drops duplicates, trivial commands and entries holding literal secrets from $HISTFILE.
# -n lists what would go, -t also drops commands that don't resolve (typos), and an
# optional glob drops entries containing it.
function zshclean() {
    emulate -L zsh
    setopt extended_glob
    local dry=0 typos=0
    while [[ $1 == -[nt] ]]; do
        [[ $1 == -n ]] && dry=1 || typos=1
        shift
    done
    local pattern=$1 buf= line entry word reason i
    local -a entries kept words
    local -A seen
    local trivial='(ls|l|ll|lt|la|x|q|r|s|clear|exit|pwd|cd|cd ..|cd -|history)'
    local secret="*((sk|rk|pk)_(live|test)_|shp(ss|at|ca)_|gh[pous]_|github_pat_|xox[abp]-|AKIA[0-9A-Z](#c16)|whsec_|(#i)(api[_-]#key|token|secret|passw(or)#d)=[\"']#[A-Za-z0-9_./+-](#c16,))*"

    fc -AI
    # Multi-line entries are stored as lines ending in a backslash.
    while IFS= read -r line; do
        buf+=$line
        [[ $line == *\\ ]] && { buf+=$'\n'; continue }
        entries+=("$buf"); buf=
    done < "$HISTFILE"

    for (( i = $#entries; i > 0; i-- )); do
        entry=${entries[i]}
        words=(${(z)entry})
        word=${(Q)words[1]}
        reason=
        if [[ -n ${seen[$entry]} ]]; then reason=duplicate
        elif [[ $entry == ${~trivial} ]]; then reason=trivial
        elif [[ $entry == ${~secret} ]]; then reason=secret
        elif [[ -n $pattern && $entry == *${~pattern}* ]]; then reason=pattern
        elif (( typos )) && [[ -n $word && $word != */* && $word != *=* && $word != \(* ]] && ! whence -- "$word" >/dev/null; then reason=unknown
        fi
        seen[$entry]=1
        if [[ -n $reason ]]; then
            (( dry )) && print -r -- "[$reason] $entry"
        else
            kept+=("$entry")
        fi
    done

    print "$#entries entries, $(( $#entries - $#kept )) to drop"
    (( dry )) && return
    print -rl -- "${(@Oa)kept}" > "$HISTFILE"
    print "Run 'exec zsh' to reload history in this shell."
}

# Wipes all of $HISTFILE and this shell's in-memory history.
function zshclear() {
    emulate -L zsh
    read -q "?Delete all history in $HISTFILE? [y/N] " || { print; return 1 }
    print
    : > "$HISTFILE"
    local size=$HISTSIZE
    HISTSIZE=0
    HISTSIZE=$size
    print "History cleared. Other open shells keep theirs until restarted."
}

# Deletes Claude Code conversations, keeping per-project memory. With <days>, only older ones.
function ccclean() {
    emulate -L zsh
    zmodload zsh/datetime
    local dir=${CLAUDE_CONFIG_DIR:-$HOME/.claude} days=$1 before
    local -a age
    if [[ -n $days ]]; then
        [[ $days == <-> ]] || { print -u2 "usage: ccclean [days]"; return 1 }
        age=(-mtime +$days)
    else
        pgrep -x claude >/dev/null && { print -u2 "Claude Code is running. Close it first, or pass a day count."; return 1 }
        read -q "?Delete every Claude Code conversation in $dir? [y/N] " || { print; return 1 }
        print
    fi
    before=$(du -sh -- $dir | cut -f1)

    find $dir/projects -regextype posix-extended -mindepth 2 -maxdepth 2 \
        \( -name '*.jsonl' -o -regex '.*/[0-9a-f-]{36}' \) $age -exec rm -rf {} +
    find $dir/{file-history,todos,shell-snapshots,session-env,debug,paste-cache}(N) \
        -mindepth 1 -maxdepth 1 $age -exec rm -rf {} +
    find $dir/projects -mindepth 1 -maxdepth 1 -type d -empty -delete

    if [[ -f $dir/history.jsonl ]]; then
        if [[ -n $days ]]; then
            jq -c --argjson cut $(( (EPOCHSECONDS - days * 86400) * 1000 )) 'select(.timestamp >= $cut)' \
                $dir/history.jsonl > $dir/history.jsonl.tmp && mv $dir/history.jsonl.tmp $dir/history.jsonl
        else
            rm -f $dir/history.jsonl
        fi
    fi
    print "$dir: $before -> $(du -sh -- $dir | cut -f1)"
}

# Machine-local additions
[[ -r "$ZDOTDIR/user.zsh" ]] && source "$ZDOTDIR/user.zsh"

# Resend CLI
export PATH="$HOME/.resend/bin:$PATH"
