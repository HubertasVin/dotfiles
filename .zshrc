#NOTE: ------------------------------------------------------------------------------
#       Variables
#      ------------------------------------------------------------------------------

# ---- Colors ----
# Define foreground colors
BLACK=$(tput setaf 0)
RED=$(tput setaf 1)
GREEN=$(tput setaf 2)
YELLOW=$(tput setaf 3)
BLUE=$(tput setaf 4)
MAGENTA=$(tput setaf 5)
CYAN=$(tput setaf 6)
WHITE=$(tput setaf 7)
# You can also define background colors if needed:
BG_BLACK=$(tput setab 0)
BG_RED=$(tput setab 1)
BG_GREEN=$(tput setab 2)
BG_YELLOW=$(tput setab 3)
BG_BLUE=$(tput setab 4)
BG_MAGENTA=$(tput setab 5)
BG_CYAN=$(tput setab 6)
BG_WHITE=$(tput setab 7)
# Special colors
BOLD=$(tput bold)
RESET=$(tput sgr0)
# History variables
HISTSIZE=10000
SAVEHIST=10000
HISTDUP=erase
# Syntax highlighting options
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
# Characters not considered part of words for word splitting
WORDCHARS=${WORDCHARS//[\/;,_=\-]/}
# Time reporting for all commands that took more than 3s
REPORTTIME=3
TIMEFMT=$' '"${CYAN}"'[Took %E; Avg CPU: %P]'${RESET}
PROMPT_EOL_MARK=''

# ---- Various exports ----
export VISUAL=nvim
export EDITOR=nvim
# PATH setup
export PATH="$HOME/.npm-global/bin:$PATH:$HOME/.dotnet/tools:$HOME/go/bin:$HOME/.cargo/bin:$HOME/.local/bin"
# Set JAVA_HOME to fix mvn Java version error
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk
# Custom cursor
export XCURSOR_THEME=Quintom_Ink
# History file
export HISTFILE="$HOME/.zsh_history"
# Chromium executable for Flutter
export CHROME_EXECUTABLE="$(command -v chromium-browser || command -v chromium)"
# Wayland export
export WAYLAND_DISPLAY=wayland-0


#NOTE: ------------------------------------------------------------------------------
#       Bindings
#      ------------------------------------------------------------------------------

function rebind-ctrl-arrows() {
	# Bind Ctrl+Left and Ctrl+Right to move by word
	bindkey "\e[1;5D" custom-backward-word
	bindkey "\e[1;5C" custom-forward-word
	# Bind Home and End to move to line start or end
	bindkey "\e[1~" beginning-of-line
	bindkey "\e[4~" end-of-line
	# Character / word delete
	bindkey '^H' custom-backward-kill-word
	bindkey '^?' backward-delete-char
	bindkey "\e[3;5~" custom-forward-kill-word
	bindkey "\e[3~" delete-char
}

# ---- Keymap fix: no vi mode -------------------------------------------
bindkey -e
to-buffer-start() { CURSOR=0; }
to-buffer-end()   { CURSOR=${#BUFFER}; }
zle -N to-buffer-start
zle -N to-buffer-end
bindkey -M emacs "\e[1;5H" to-buffer-start		# Ctrl+Home -> start of buffer
bindkey -M emacs "\e[1;5F" to-buffer-end		# Ctrl+End  -> end of buffer
bindkey -M emacs "\e[4;5~" to-buffer-end		# Ctrl+End  (alternate encoding)
bindkey -M emacs "\e[1;5A" up-line-or-history	# Ctrl+Up
bindkey -M emacs "\e[1;5B" down-line-or-history # Ctrl+Down
bindkey -M emacs "\e[1;2D" backward-char		# Shift+Left
bindkey -M emacs "\e[1;2C" forward-char			# Shift+Right
bindkey -M emacs '^J' self-insert				# Newline bind Ctrl+j
# -----------------------------------------------------------------------


#NOTE: ------------------------------------------------------------------------------
#       Settings
#      ------------------------------------------------------------------------------

setopt appendhistory
setopt extended_glob
setopt prompt_subst
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups
setopt inc_append_history_time
setopt hist_fcntl_lock
setopt hist_save_by_copy
setopt extended_history

autoload -Uz compinit && compinit

zle -N zle-line-init rebind-ctrl-arrows
zle -N zle-keymap-select rebind-ctrl-arrows


#NOTE: ------------------------------------------------------------------------------
#       Zinit setup
#      ------------------------------------------------------------------------------

# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
	mkdir -p "$(dirname $ZINIT_HOME)"
	git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Load zinit
source "${ZINIT_HOME}/zinit.zsh"


#NOTE: ------------------------------------------------------------------------------
#       ZSH Extensions
#      ------------------------------------------------------------------------------

# Add ZSH plugins
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-syntax-highlighting
zinit light Aloxaf/fzf-tab

# Add snippets
zinit snippet OMZL::git.zsh
zinit snippet OMZP::git
zinit snippet OMZP::aws
zinit snippet OMZP::kubectl
zinit snippet OMZP::kubectx
zinit snippet OMZP::command-not-found
# Disable esc unnecessary mappings
bindkey -M emacs '\e^M' accept-line
bindkey -M vicmd '\e^M' accept-line

zinit cdreplay -q

# Completion enhancements
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'


#NOTE: ------------------------------------------------------------------------------
#       Aliases
#      ------------------------------------------------------------------------------

alias clr="clear"
alias ll="ls -lah"
alias gadd="git add -A"
alias gcommit="git commit -a"
alias gcheck="git checkout"
alias gpull="git pull --rebase"
alias gpush="git push origin -u @"
alias glog="git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"
alias backup-device="~/tools/backup/borg-backup.sh"
alias restore-device="~/tools/backup/borg-restore.sh"
alias ..="cd .."
alias -- -="cd -"
alias ranger='ranger --choosedir=$HOME/.rangerdir; LASTDIR=$(cat $HOME/.rangerdir); cd $LASTDIR'
alias restart-adb="adb kill-server && adb start-server"
alias poweroff="/usr/sbin/poweroff"
alias reboot="/usr/sbin/reboot"
alias suspend="systemctl suspend -i"
alias logout="kill -9 -1"


#NOTE: ------------------------------------------------------------------------------
#       Git diff stats variable setup to display in oh-my-posh
#      ------------------------------------------------------------------------------

function update_git_diff_stats() {
	eval "$("$HOME/tools/get-git-diff-stats.sh")"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd update_git_diff_stats
add-zsh-hook chpwd update_git_diff_stats


#NOTE: ------------------------------------------------------------------------------
#       Custom QoL functions
#      ------------------------------------------------------------------------------

mkcd() {
	if [ -d "$1" ]; then
		echo "Error: Directory '$1' already exists."
	else
		mkdir "$1" && cd "$1" || return
	fi
}

gtag() {
	case "${1:-}" in
		push)
			if [[ -n "${2:-}" ]]; then
				git push origin "refs/tags/$2"
			else
				git push origin --tags
			fi
			;;
		""|-h|--help)
			echo "Usage:"
			echo "  gtag [-m message] <tag-name> [commit-hash]   - Tag commit (defaults to HEAD)"
			echo "  gtag push [tag-name]                         - Push tag(s) to origin"
			;;
		*)
			local message=""

			while [[ $# -gt 0 ]]; do
				case "$1" in
					-m|--message)
						if [[ -z "${2:-}" ]]; then
							echo "Error: missing message after $1"
							return 1
						fi
						message="$2"
						shift 2
						;;
					--)
						shift
						break
						;;
					-*)
						echo "Error: unknown option '$1'"
						return 1
						;;
					*)
						break
						;;
				esac
			done

			local tag="${1:-}"
			local commit="${2:-HEAD}"

			if [[ -z "$tag" ]]; then
				echo "Error: missing tag name"
				echo "Usage: gtag [-m message] <tag-name> [commit-hash]"
				return 1
			fi

			if [[ -n "$message" ]]; then
				git tag -a "$tag" "$commit" -m "$message"
			else
				git tag "$tag" "$commit"
			fi

			echo "Tag '$tag' created. Use 'gtag push' to push it."
			;;
	esac
}

pdata() {
	local pid="${1:?usage: pdata <pid>}"
	local -a d
	d=($(ps -o pid=,comm=,etime=,nlwp=,rss= -p "$pid"))
	[[ ${#d[@]} -eq 5 ]] || { echo "pdata: no such pid $pid" >&2; return 1; }
	local mem=$(numfmt --to=iec $(( d[4] * 1024 )))
	echo "Program \"${d[1]}\" has taken ${d[2]} and is assigned ${d[3]} threads and $mem of RAM."
}


#NOTE: ------------------------------------------------------------------------------
#       Load additional environment settings
#      ------------------------------------------------------------------------------

# SDKMAN
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
# Homebrew
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
# Oh-my-posh prompt
eval "$(oh-my-posh init zsh --config $HOME/.config/ohmyposh.toml)"

# Completion enhancements
eval "$(fzf --zsh)"
eval "$(zoxide init --cmd cd zsh)"
source $(brew --prefix)/share/zsh-history-substring-search/zsh-history-substring-search.zsh

# Bind the up and down arrow keys to search through history with typed context
bindkey "^[[A" history-substring-search-up
bindkey "^[[B" history-substring-search-down


#NOTE: ------------------------------------------------------------------------------
#       Helper functions for binds
#      ------------------------------------------------------------------------------

# Helper functions for binds
function custom-backward-kill-word() {
	[[ -z "$LBUFFER" ]] && return 0
	if [[ "${LBUFFER: -1}" =~ [[:alnum:]] ]]; then
		LBUFFER=${LBUFFER/%([[:alnum:]]#)/}
	else
		LBUFFER=${LBUFFER/%([^[:alnum:]]#)/}
	fi
	zle -R
}
zle -N custom-backward-kill-word

function custom-forward-kill-word() {
	[[ -z "$RBUFFER" ]] && return 0
	if [[ "${RBUFFER:0:1}" =~ [[:alnum:]] ]]; then
		RBUFFER=${RBUFFER/#([[:alnum:]]#)/}
	else
		RBUFFER=${RBUFFER/#([^[:alnum:]]#)/}
	fi
	zle -R
}
zle -N custom-forward-kill-word

# Custom widget for moving the cursor left (Ctrl+Left)
function custom-backward-word() {
	[[ -z "$LBUFFER" ]] && return 0
	local word
	if [[ "${LBUFFER: -1}" =~ [[:alnum:]] ]]; then
		word=${LBUFFER##*[^[:alnum:]]}
	else
		word=${LBUFFER##*([[:alnum:]])}
	fi
	LBUFFER=${LBUFFER%$word}
	RBUFFER="$word$RBUFFER"
	zle -R
}
zle -N custom-backward-word

# Custom widget for moving the cursor right (Ctrl+Right)
function custom-forward-word() {
	[[ -z "$RBUFFER" ]] && return 0
	local word
	if [[ "${RBUFFER:0:1}" =~ [[:alnum:]] ]]; then
		word=${RBUFFER%%[^[:alnum:]]*}
	else
		word=${RBUFFER%%[[:alnum:]]*}
	fi
	LBUFFER+=$word
	RBUFFER=${RBUFFER#$word}
	zle -R
}
zle -N custom-forward-word

export HSA_OVERRIDE_GFX_VERSION=10.3.0
