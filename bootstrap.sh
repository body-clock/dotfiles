#!/usr/bin/env bash
set -euo pipefail

# Additive bootstrap — installs only what a Rails machine + these dotfiles need.
# Everything else is installed on demand (`brew install <x>`, add to mise.toml).

DOTFILES="$HOME/dotfiles"
DOTFILES_REPO="https://github.com/body-clock/dotfiles.git"

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }

# The macOS Git shim needs the command line tools too.
if ! xcode-select -p &>/dev/null; then
  step "Installing Xcode Command Line Tools"
  xcode-select --install
  echo "Re-run bootstrap.sh once CLT install finishes."
  exit 0
fi

if [ ! -e "$DOTFILES/.git" ]; then
  step "Cloning dotfiles"
  git clone --recursive "$DOTFILES_REPO" "$DOTFILES"
else
  step "Updating dotfiles"
  git -C "$DOTFILES" pull --ff-only || echo "Using the existing checkout." >&2
  git -C "$DOTFILES" submodule update --init --recursive
fi

export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
if ! command -v brew &>/dev/null; then
  step "Installing Homebrew"
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(brew shellenv)"

if ! command -v mise &>/dev/null; then
  step "Installing mise"
  curl -fsSL https://mise.run | sh
fi

step "Installing Homebrew packages (Brewfile)"
brew bundle --file="$DOTFILES/Brewfile"

# Link mise's config before installing runtimes. Keep OMP state outside Git
# by creating its directory before Stow can link the whole tree.
step "Symlinking dotfiles"
cd "$DOTFILES"
mkdir -p "$HOME/.config" "$HOME/.omp/agent"
stow --target="$HOME" --ignore='\.lock$' \
  aerospace ghostty git ideavim karabiner mise omp tinted-theming \
  tmux tmuxinator tuicr zed zsh
if [[ -e "$HOME/.config/nvim" && ! -L "$HOME/.config/nvim" ]]; then
  echo "Keeping existing ~/.config/nvim. Skipping the Neovim link." >&2
else
  ln -sfn "$DOTFILES/bodyclock.nvim/.config/nvim" "$HOME/.config/nvim"
fi

# Tinty generates the theme file referenced by Ghostty's config. A fresh
# machine has neither Tinty's downloaded schemes/templates nor that file yet.
step "Initializing terminal theme"
mkdir -p "$HOME/.config/ghostty/themes"
tinty install --quiet
tinty apply base16-tarot --quiet

step "Installing runtimes (mise)"
mise install

step "Installing Rails, Bundler + tmuxinator"
eval "$(mise activate bash)"
gem install --no-document rails bundler tmuxinator
"$HOME/.config/tmux/scripts/rescue-install-agent.sh" || true

step "Starting PostgreSQL"
brew services start postgresql@17

step "Installing pi"
npm install -g @earendil-works/pi-coding-agent
pi install npm:pi-subagents
pi install npm:pi-ask-user

step "Done"
cat <<'EOF'

Manual steps remaining (secrets — deliberately not in this repo):
  gh auth login
  restore SSH keys (700 on ~/.ssh, 600 on private keys)
  git config --global user.name / user.email   (new job identity)
  npm login                                     (re-create ~/.npmrc token)

EOF
