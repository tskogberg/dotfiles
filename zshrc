# Set UTF-8 as default
export LANG=sv_SE.UTF-8
export LC_ALL=sv_SE.UTF-8

# Path to your oh-my-zsh configuration.
ZSH=$HOME/.oh-my-zsh

# Set name of the theme to load.
# Look in ~/.oh-my-zsh/themes/
# Optionally, if you set this to "random", it'll load a random theme each
# time that oh-my-zsh is loaded.
ZSH_THEME="headie"

# Set to this to use case-sensitive completion
# CASE_SENSITIVE="true"

# Comment this out to disable weekly auto-update checks
# DISABLE_AUTO_UPDATE="true"

# Uncomment following line if you want to disable colors in ls
# DISABLE_LS_COLORS="true"

# Uncomment following line if you want to disable autosetting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment following line if you want red dots to be displayed while waiting for completion
# COMPLETION_WAITING_DOTS="true"

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
plugins=(brew bundler git gem headie zsh-syntax-highlighting)

# On a devbox, project runtimes come from devbox's tmp/devbox/binwrappers.
# asdf shims would shadow them (e.g. an old Elixir), so skip asdf there.
# /devbox exists before ~/.profile sets DEVBOX, so test the path instead.
[[ -d /devbox ]] && IS_DEVBOX=true || IS_DEVBOX=false
$IS_DEVBOX || plugins+=(asdf)

# This will fix completion warning: https://github.com/robbyrussell/oh-my-zsh/issues/6461
ZSH_DISABLE_COMPFIX=true
source $ZSH/oh-my-zsh.sh

# Custom plugins/setup
for file in ~/.dotfiles/zsh/*.sh; do
  source "$file"
done

# Customize to your needs...
export PATH=/usr/local/bin:/usr/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH

# Load bs env
[[ -s "$HOME/.bs/profile" ]] && source "$HOME/.bs/profile"

# Load .profile, VMs need it
[[ -s ~/.profile ]] && source ~/.profile

# Added by the Heroku Toolbelt
export PATH="/usr/local/heroku/bin:$PATH"

# Store ssh password in keychain. This will stop git from asking for the password.
[[ $OSTYPE =~ "darwin" ]] && ssh-add -K

# RVM
[[ -s "$HOME/.rvm/scripts/rvm" ]] && source "$HOME/.rvm/scripts/rvm"

# Devbox, workaround for the command cache.
[[ -s "$HOME/.shell_local" ]] && source "$HOME/.shell_local"

export PATH="$HOME/.yarn/bin:$HOME/.config/yarn/global/node_modules/.bin:$PATH"
export PATH="/usr/local/opt/qt/bin:$PATH"
export PATH="/home/tomas/.local/bin:$PATH"

# herdr: hs <branch> [base] checks out a branch in a worktree for the Feature work tab, hs-done removes it
alias hs="$HOME/.bin/herdr-session"
alias hs-done="$HOME/.bin/herdr-session-done"
alias claude-restart="$HOME/.bin/herdr-claude-restart"
alias review-restart="$HOME/.bin/herdr-review-restart"

# herdr restores panes as plain shells after a restart, so at the first prompt a pane labelled "review" starts its
# review again, and one labelled "shell" runs the project's start-of-day commands (see herdr-startup). Only once per
# pane: Ctrl-C leaves a normal shell, and shells started inside it inherit HERDR_PANE_STARTED. start_herdr sets that
# itself, as it starts the review and the start-of-day commands in its new panes.
if [[ -n $HERDR_PANE_ID && -z $HERDR_PANE_STARTED ]]; then
  _herdr_pane_after_restore() {
    add-zsh-hook -d precmd _herdr_pane_after_restore
    export HERDR_PANE_STARTED=1
    local label=$("${HERDR_BIN_PATH:-herdr}" pane get "$HERDR_PANE_ID" 2>/dev/null | jq -r '.result.pane.label' 2>/dev/null)
    case $label in
      review) $HOME/.bin/herdr-review ;;
      shell) $HOME/.bin/herdr-startup ;;
    esac
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _herdr_pane_after_restore
fi

export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'

if ! $IS_DEVBOX; then
  export ASDF_DATA_DIR="$HOME/.asdf"
  export PATH="$ASDF_DATA_DIR/shims:$PATH"
else
  # Drop shims inherited from a parent shell or tmux started before this check.
  path=(${path:#*/.asdf/shims})
fi

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# Devbox
export DEV_HOST="devbox.lan"

# Starship
eval "$(starship init zsh)"

# shadowenv
source /devbox/script/support/profile

# reuse ssh-agent and keys
ssh-add -l &>/dev/null
if command -v keychain >/dev/null 2>&1; then
  # Keychain is installed, proceed with the eval command
  eval `keychain --eval --agents ssh id_ed25519`
else
  # Keychain is not installed, fall back to a manual ssh-agent setup
  if ! pgrep -f "ssh-agent" > /dev/null; then
    eval "$(ssh-agent -s)" > /dev/null
  fi
  ssh-add -l > /dev/null || ssh-add
fi
