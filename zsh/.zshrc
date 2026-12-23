# Keep Powerlevel10k's instant prompt near the top of this file.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Keep PATH stable when re-sourcing this file.
typeset -U path
path=("$HOME/.local/bin" /opt/homebrew/bin /usr/local/bin $path)
if (( $+commands[brew] )); then
  eval "$(brew shellenv)"
  path=("$HOMEBREW_PREFIX/opt/curl/bin" $path)
fi

export TERM="xterm-256color"
export PYENV_ROOT="$HOME/.pyenv"
export PGGSSENCMODE="disable"
export TINTED_TMUX_OPTION_ACTIVE=1
export TINTED_TMUX_OPTION_STATUSBAR=1

export ZSH="$HOME/.oh-my-zsh"
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  ZSH_THEME=""
  plugins=(git rails)
  if [[ -d "${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-syntax-highlighting" ]]; then
    plugins+=(zsh-syntax-highlighting)
  fi
  source "$ZSH/oh-my-zsh.sh"
fi

(( $+commands[mise] )) && eval "$(mise activate zsh)"
if [[ -x "$HOME/.local/share/mise/shims/zoxide" ]]; then
  eval "$("$HOME/.local/share/mise/shims/zoxide" init zsh)"
elif (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

if [[ -r "$HOMEBREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme" ]]; then
  source "$HOMEBREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme"
  [[ -r ~/.p10k.zsh ]] && source ~/.p10k.zsh
fi

(( $+commands[fzf] )) && source <(fzf --zsh)
[[ -r ~/.config/fzf/tinted.sh ]] && source ~/.config/fzf/tinted.sh
[[ -r ~/.zsh_aliases ]] && source ~/.zsh_aliases

# Optional work tools
[[ -r ~/.cdl-ssm-util/session-zsh-snippet.sh ]] && source ~/.cdl-ssm-util/session-zsh-snippet.sh
alias aws-whoami="aws --output yaml sts get-caller-identity"
aws-profile() {
  if (( $# )); then
    export AWS_PROFILE="$1"
  fi
  print -r -- "$AWS_PROFILE"
}
