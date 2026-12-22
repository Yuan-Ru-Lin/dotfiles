export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="TheOne"
plugins=(git zsh-syntax-highlighting)
source $ZSH/oh-my-zsh.sh

export PATH="$HOME/.local/bin:$PATH"
export EDITOR=nvim
alias vim="nvim"
alias imgcat="kitten icat"

[[ -n $SSH_CONNECTION ]] && unset SSH_ASKPASS GIT_ASKPASS

function chpwd() { ls }

export JULIA_NUM_THREADS=auto
export JULIA_PROJECT="@."
export DRWATSON_SAFESAVE=true
export CLAUDE_CODE_SUBAGENT_MODEL="opus"
export CLAUDE_CODE_SUBAGENT_MODEL_FORCE="1"

source $HOME/.local/share/zshrc_local.sh

. "$HOME/.cargo/env"
