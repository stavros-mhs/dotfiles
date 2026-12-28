# Git Bash prompt: Git's default, with "$" on the same line as the path.
# Git reads this file instead of its own prompt (see /etc/profile.d/git-prompt.sh).
PS1='\[\033]0;$TITLEPREFIX:$PWD\007\]' # window title
PS1="$PS1"'\[\033[32m\]\u@\h ' # green user@host
PS1="$PS1"'\[\033[35m\]$MSYSTEM ' # purple MSYSTEM (CLANGARM64 on ARM)
PS1="$PS1"'\[\033[33m\]\w'     # yellow folder
if test -n "$BASH_VERSION" && test -z "$WINELOADERNOEXEC"
then
	GIT_EXEC_PATH="$(git --exec-path 2>/dev/null)"
	COMPLETION_PATH="${GIT_EXEC_PATH%/libexec/git-core}"
	COMPLETION_PATH="${COMPLETION_PATH%/lib/git-core}"
	COMPLETION_PATH="$COMPLETION_PATH/share/git/completion"
	if test -f "$COMPLETION_PATH/git-prompt.sh"
	then
		. "$COMPLETION_PATH/git-completion.bash"
		. "$COMPLETION_PATH/git-prompt.sh"
		PS1="$PS1"'\[\033[36m\]`__git_ps1`' # cyan branch
	fi
fi
PS1="$PS1"'\[\033[0m\] $ '     # "$" on the same line
