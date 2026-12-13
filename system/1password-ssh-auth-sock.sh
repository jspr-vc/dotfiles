# Use 1Password's agent only for local logins. Over SSH, keep the agent the client forwarded.
if [ -z "$SSH_CONNECTION" ]; then
    export SSH_AUTH_SOCK=~/.1password/agent.sock
fi
