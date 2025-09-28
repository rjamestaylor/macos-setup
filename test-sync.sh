#!/bin/bash

# Test script to demonstrate sync functionality

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Testing sync detection..."

# Show what files would be synced
echo "Files that will be checked:"
echo "  ~/.zshrc"
echo "  ~/.zprofile"
echo "  ~/.gitconfig"
echo "  ~/.p10k.zsh"
echo "  ~/.config/ghostty/config"
echo "  ~/.ssh/config"
echo "  ~/.aws/config"
echo

# Check for differences without user interaction
echo "Checking for differences..."

# Compare .zshrc
if ! diff -q "$HOME/.zshrc" "$SCRIPT_DIR/dotfiles/.zshrc" > /dev/null 2>&1; then
    echo "❌ .zshrc has differences"
    echo "   System: $(wc -l < "$HOME/.zshrc") lines"
    echo "   Repo:   $(wc -l < "$SCRIPT_DIR/dotfiles/.zshrc") lines"
else
    echo "✅ .zshrc is in sync"
fi

# Compare other files
for file in .zprofile .gitconfig .p10k.zsh; do
    if [[ -f "$HOME/$file" && -f "$SCRIPT_DIR/dotfiles/$file" ]]; then
        if ! diff -q "$HOME/$file" "$SCRIPT_DIR/dotfiles/$file" > /dev/null 2>&1; then
            echo "❌ $file has differences"
        else
            echo "✅ $file is in sync"
        fi
    elif [[ -f "$HOME/$file" ]]; then
        echo "❌ $file exists in system but not in repo"
    else
        echo "⚠️  $file not found in system"
    fi
done

# Check ghostty config
if [[ -f "$HOME/.config/ghostty/config" && -f "$SCRIPT_DIR/dotfiles/.config/ghostty/config" ]]; then
    if ! diff -q "$HOME/.config/ghostty/config" "$SCRIPT_DIR/dotfiles/.config/ghostty/config" > /dev/null 2>&1; then
        echo "❌ ghostty config has differences"
    else
        echo "✅ ghostty config is in sync"
    fi
elif [[ -f "$HOME/.config/ghostty/config" ]]; then
    echo "❌ ghostty config exists in system but not in repo"
else
    echo "⚠️  ghostty config not found"
fi

echo
echo "To run the interactive sync, use:"
echo "  cd $SCRIPT_DIR && ./sync-config.sh"