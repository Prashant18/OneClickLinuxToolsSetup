#!/bin/bash

set -euo pipefail

# Function to check if a command exists
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# Install required packages if not present, with retry
echo "Installing required packages..."
for attempt in {1..3}; do
  if sudo dnf install -y zsh git util-linux; then
    break
  else
    echo "Attempt $attempt failed. Retrying..."
    sleep 2
  fi
done

# Install Oh My Zsh if not already installed, with unattended flag
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "Installing Oh My Zsh..."
  for attempt in {1..3}; do
    if sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" --unattended; then
      break
    else
      echo "Attempt $attempt failed. Retrying..."
      sleep 2
    fi
  done
else
  echo "Oh My Zsh is already installed."
fi

# Set up ZSH_CUSTOM
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# Function for git clone with retry
git_clone_with_retry() {
  local repo_url="$1"
  local target_dir="$2"
  for attempt in {1..3}; do
    if git clone "$repo_url" "$target_dir"; then
      break
    else
      echo "Attempt $attempt failed for $repo_url. Retrying..."
      sleep 2
    fi
  done
}

# Install zsh-autosuggestions if not present
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
  echo "Installing zsh-autosuggestions..."
  git_clone_with_retry https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
else
  echo "zsh-autosuggestions is already installed."
fi

# Install zsh-syntax-highlighting if not present
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
  echo "Installing zsh-syntax-highlighting..."
  git_clone_with_retry https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
else
  echo "zsh-syntax-highlighting is already installed."
fi

# Configure .zshrc
ZSHRC="$HOME/.zshrc"

# Backup .zshrc if no backup exists
if [ ! -f "$ZSHRC.bak" ]; then
  cp "$ZSHRC" "$ZSHRC.bak"
  echo "Backed up .zshrc to .zshrc.bak"
fi

# Set theme to robbyrussell if not already set
if ! grep -q 'ZSH_THEME="robbyrussell"' "$ZSHRC"; then
  echo "Setting ZSH_THEME to robbyrussell..."
  sed -i 's/ZSH_THEME=".*"/ZSH_THEME="robbyrussell"/' "$ZSHRC"
else
  echo "ZSH_THEME is already set to robbyrussell."
fi

# Add plugins if not already added
plugins_to_add=("git" "zsh-autosuggestions" "zsh-syntax-highlighting")

# Extract current plugins
current_plugins_line=$(grep '^plugins=' "$ZSHRC" || echo "plugins=()")
current_plugins=$(echo "$current_plugins_line" | sed 's/plugins=(\(.*\))/\1/')

# Add missing plugins
updated_plugins="$current_plugins"
for plugin in "${plugins_to_add[@]}"; do
  if ! echo "$updated_plugins" | grep -qw "$plugin"; then
    updated_plugins="$updated_plugins $plugin"
  fi
done

# Update .zshrc if plugins changed
if [ "$current_plugins" != "$updated_plugins" ]; then
  echo "Updating plugins in .zshrc..."
  sed -i "s/^plugins=(.*)$/plugins=($updated_plugins)/" "$ZSHRC"
else
  echo "Plugins are already configured."
fi

# Change default shell to zsh if not already
if [ "$SHELL" != "$(which zsh)" ]; then
  echo "Changing default shell to zsh..."
  if ! grep -q "$(which zsh)" /etc/shells; then
    echo "$(which zsh)" | sudo tee -a /etc/shells
  fi
  chsh -s "$(which zsh)"
else
  echo "Default shell is already zsh."
fi

echo "Setup complete. Please log out and log back in to start using zsh with the new configuration. This script configures for the current user only (e.g., ec2-user). On next SSH/login, zsh will automatically be your shell if chsh succeeded."
