#!/bin/bash

# Configuration sync script for macos-setup
# Detects changes between system config and repo, asks user for each difference

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$SCRIPT_DIR/dotfiles"

# Configuration mappings: system_path:repo_path
declare -a CONFIG_FILES=(
    "$HOME/.zshrc:$DOTFILES_DIR/.zshrc"
    "$HOME/.zprofile:$DOTFILES_DIR/.zprofile"
    "$HOME/.gitconfig:$DOTFILES_DIR/.gitconfig"
    "$HOME/.p10k.zsh:$DOTFILES_DIR/.p10k.zsh"
    "$HOME/.config/ghostty/config:$DOTFILES_DIR/.config/ghostty/config"
    "$HOME/.ssh/config:$DOTFILES_DIR/.ssh/config"
    "$HOME/.aws/config:$DOTFILES_DIR/.aws/config"
)

# Function to print colored output
print_color() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Function to ask user for confirmation
ask_user() {
    local prompt=$1
    local response
    while true; do
        echo -en "${YELLOW}${prompt} (y/n/d/s): ${NC}"
        read -r response
        case $response in
            [Yy]* ) return 0;;
            [Nn]* ) return 1;;
            [Dd]* ) return 2;; # Show diff
            [Ss]* ) return 3;; # Skip
            * ) echo "Please answer y (yes), n (no), d (show diff), or s (skip).";;
        esac
    done
}

# Function to show diff between files
show_diff() {
    local system_file=$1
    local repo_file=$2

    print_color $BLUE "=== Diff for $system_file ==="
    echo "Repository file: $repo_file"
    echo "System file: $system_file"
    echo

    if [[ ! -f "$repo_file" ]]; then
        print_color $RED "Repository file does not exist!"
        return 1
    fi

    if [[ ! -f "$system_file" ]]; then
        print_color $RED "System file does not exist!"
        return 1
    fi

    # Show the diff
    echo "Showing diff (repository -> system):"
    if command -v colordiff &> /dev/null; then
        colordiff -u "$repo_file" "$system_file" 2>/dev/null
        local diff_status=$?
    else
        diff -u "$repo_file" "$system_file" 2>/dev/null
        local diff_status=$?
    fi

    if [[ $diff_status -eq 0 ]]; then
        echo "Files are identical (this shouldn't happen)"
    elif [[ $diff_status -eq 1 ]]; then
        echo "Differences shown above."
    else
        echo "Error running diff command"
    fi
    echo
    print_color $YELLOW "Press Enter to continue..."
    read -r
}

# Function to backup a file
backup_file() {
    local file=$1
    local backup="${file}.backup.$(date +%Y%m%d_%H%M%S)"
    cp "$file" "$backup"
    print_color $YELLOW "Backed up $file to $backup"
}

# Function to sync a single file
sync_file() {
    local system_file=$1
    local repo_file=$2

    # Check if system file exists
    if [[ ! -f "$system_file" ]]; then
        print_color $YELLOW "System file $system_file does not exist, skipping..."
        return
    fi

    # Check if repo file exists
    if [[ ! -f "$repo_file" ]]; then
        print_color $YELLOW "Repository file $repo_file does not exist"
        if ask_user "Create new file in repository?"; then
            # Create directory if it doesn't exist
            mkdir -p "$(dirname "$repo_file")"
            cp "$system_file" "$repo_file"
            print_color $GREEN "Created $repo_file"
        fi
        return
    fi

    # Compare files
    if ! diff -q "$system_file" "$repo_file" > /dev/null; then
        print_color $RED "Difference detected: $system_file"

        while true; do
            ask_user "Update repository file $repo_file?"
            case $? in
                0) # Yes
                    backup_file "$repo_file"
                    cp "$system_file" "$repo_file"
                    print_color $GREEN "Updated $repo_file"
                    break
                    ;;
                1) # No
                    print_color $YELLOW "Skipped $repo_file"
                    break
                    ;;
                2) # Show diff
                    show_diff "$system_file" "$repo_file"
                    ;;
                3) # Skip
                    print_color $YELLOW "Skipped $repo_file"
                    break
                    ;;
            esac
        done
    else
        print_color $GREEN "✓ $system_file is in sync"
    fi
}

# Main function
main() {
    print_color $BLUE "=== macOS Configuration Sync ==="
    echo "This script will compare your current system configuration with the repository."
    echo "For each difference found, you can choose to:"
    echo "  y - Update the repository file"
    echo "  n - Keep the repository file unchanged"
    echo "  d - Show the diff between files"
    echo "  s - Skip this file"
    echo

    local changes_found=false

    for config_mapping in "${CONFIG_FILES[@]}"; do
        IFS=':' read -r system_file repo_file <<< "$config_mapping"

        echo "Checking: $system_file"

        # Check if files differ
        if [[ -f "$system_file" && -f "$repo_file" ]]; then
            if ! diff -q "$system_file" "$repo_file" > /dev/null; then
                changes_found=true
            fi
        elif [[ -f "$system_file" && ! -f "$repo_file" ]]; then
            changes_found=true
        fi

        sync_file "$system_file" "$repo_file"
        echo
    done

    if [[ "$changes_found" == "true" ]]; then
        print_color $BLUE "=== Summary ==="
        echo "Sync complete! Check git status to see what changed:"
        echo "  cd $SCRIPT_DIR && git status"
        echo "  cd $SCRIPT_DIR && git diff"
        echo
        echo "If you're satisfied with the changes, commit them:"
        echo "  cd $SCRIPT_DIR && git add . && git commit -m 'Update config from system'"
    else
        print_color $GREEN "All configuration files are in sync!"
    fi
}

# Run main function
main "$@"