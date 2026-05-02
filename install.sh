#!/bin/bash

# Mighty-Sort Installer

echo "Installing Mighty-Sort..."

# Ensure bin is executable
chmod +x "$(dirname "$0")/bin/mighty-sort.sh"

# Get absolute path
SCRIPT_PATH="$(realpath "$(dirname "$0")/bin/mighty-sort.sh")"

# Detect Shell
if [[ "$SHELL" == *"zsh"* ]]; then
    CONF_FILE="$HOME/.zshrc"
elif [[ "$SHELL" == *"bash"* ]]; then
    CONF_FILE="$HOME/.bashrc"
else
    echo "Unsupported shell. Please add the alias manually."
    exit 1
fi

# Add alias if not present
if ! grep -q "alias mighty-sort=" "$CONF_FILE"; then
    echo -e "\n# Mighty-Sort Alias\nalias mighty-sort='bash $SCRIPT_PATH'" >> "$CONF_FILE"
    echo "Success! Alias 'mighty-sort' added to $CONF_FILE"
else
    echo "Alias already exists in $CONF_FILE"
fi

echo "Installation complete. Please run 'source $CONF_FILE' to start using mighty-sort."
