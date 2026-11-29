#
# User configuration sourced by all invocations of the shell
#

# Define Zim location
ZIM_HOME=${ZDOTDIR:-${HOME}}/.zim

# OS type
case "$OSTYPE" in
    linux*)     OS=Linux;;
    darwin*)    OS=Mac;;
    cygwin*)    OS=Cygwin;;
    *)          OS="unknow:${OSTYPE}"
esac

if [ "$OS" = 'Mac' ]; then

typeset -U path PATH
    path=(
      # The Homebrew coreutils gnubin directory used to lead this list, which
      # put GNU ls/cp/rm/date ahead of the BSD ones.  Nix now installs plain
      # coreutils system-wide (see nix-config common-darwin.nix), so the GNU
      # tools keep winning without Homebrew.
      /run/current-system/sw/bin
      /opt/homebrew/bin
      $HOME/.cache/.bun/bin
      $path
    )
export PATH
export HOMEBREW_NO_AUTO_UPDATE=1
# agent-scripts update-plugins.sh: apply the Codex Nowledge lean patch on each refresh.
export NOWLEDGE_LEAN_CODEX=1
alias ls='gls'
export EMACS=/opt/homebrew/bin/emacs
export EMACSC=/opt/homebrew/bin/emacsclient
export emacsclient=/opt/homebrew/bin/emacsclient
fi

# Linux settings
if [ "$OS" = 'Linux' ]; then
  # Ensure Nix is available for non-interactive shells (deploy-rs, ssh, etc.)
  if [ -d /nix/var/nix/profiles/default/bin ]; then
    path=(/nix/var/nix/profiles/default/bin $path)
  fi
fi

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$HOME/.emacs.d:$HOME/.emacs.d/bin:$PYENV_ROOT/bin:$HOME/local/bin:$PATH"
path+=("$HOME/Projects/agent-scripts/scripts")
# LM Studio CLI (lms)
path+=("$HOME/.cache/lm-studio/bin")

# go
export GOPATH=$HOME/go
export PATH=$PATH:/usr/local/go/bin:$GOPATH/bin:$HOME/.local/bin

# npm global prefix (moved off ~/.local to avoid collision with native claude's ~/.local/bin)
# Lives here, not in .zshrc, so non-interactive shells (Claude Code hooks) find it too.
export PATH="$HOME/.local/npm-global/bin:$PATH"

# export TERM='xterm-256color'
# export TERM='screen-256color'
# export TERM='dvtm-256color'
# export TERM='vt100'
# export TERM='~/local/share/terminfo/d/dvtm-256color'

export EDITOR='vim'

# https://stackoverflow.com/questions/5947742/how-to-change-the-output-color-of-echo-in-linux
# example : echo -e "I ${RED}love${CR} Stack Overflow"

# Reset
CR='\033[0m'              # Color Reset

# Regular Colors
export BLACK='\033[0;30m'        # Black
export RED='\033[0;31m'          # Red
export GREEN='\033[0;32m'        # Green
export YELLOW='\033[0;33m'       # Yellow
export BLUE='\033[0;34m'         # Blue
export PURPLE='\033[0;35m'       # Purple
export CYAN='\033[0;36m'         # Cyan
export WHITE='\033[0;37m'        # White

# Background
export BG_BLACK='\033[40m'       # Black
export BG_RED='\033[41m'         # Red
export BG_GREEN='\033[42m'       # Green
export BG_YELLOW='\033[43m'      # Yellow
export BG_BLUE='\033[44m'        # Blue
export BG_PURPLE='\033[45m'      # Purple
export BG_CYAN='\033[46m'        # Cyan
export BG_WHITE='\033[47m'       # White

# skip Completion in /etc/zshrc
skip_global_compinit=1

export LANG=en_US.UTF-8

export IC_BOX="marcus@mac-mini-m1.local"

# >>> grok installer >>>
# PATH + fpath live here so non-interactive shells find grok, and so zim's
# single compinit in .zshrc picks up the completions. Do not call compinit
# here — zim already does that once.
export PATH="$HOME/.grok/bin:$PATH"
fpath=(~/.grok/completions/zsh $fpath)
# <<< grok installer <<<
