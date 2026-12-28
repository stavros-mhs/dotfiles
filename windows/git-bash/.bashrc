# Start ssh-agent once per sign-in and load the SSH key (asks for its passphrase once).
# From GitHub's guide "Working with SSH key passphrases" (Git for Windows).
# Only in interactive terminals, so scripts and tools never wait on a passphrase prompt.
if [[ $- == *i* ]] && [ -t 0 ]; then
    env=~/.ssh/agent.env
    agent_load_env () { test -f "$env" && . "$env" >| /dev/null ; }
    agent_start () {
        (umask 077; ssh-agent >| "$env")
        . "$env" >| /dev/null ; }
    agent_load_env
    # 0 = agent running with key; 1 = agent without key; 2 = agent not running
    agent_run_state=$(ssh-add -l >| /dev/null 2>&1; echo $?)
    if [ ! "$SSH_AUTH_SOCK" ] || [ $agent_run_state = 2 ]; then
        agent_start
        ssh-add
    elif [ "$SSH_AUTH_SOCK" ] && [ $agent_run_state = 1 ]; then
        ssh-add
    fi
    unset env agent_run_state
fi
