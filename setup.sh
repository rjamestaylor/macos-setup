#!/bin/bash

# macOS Setup Script
# Automated deployment of CLI configuration across macOS systems
# Usage: curl -fsSL https://raw.githubusercontent.com/rjamestaylor/macos-setup/main/setup.sh | bash

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running on macOS
check_macos() {
    if [[ "$(uname)" != "Darwin" ]]; then
        log_error "This script is designed for macOS only"
        exit 1
    fi
    log_success "Running on macOS"
}

# Install Homebrew if not present
install_homebrew() {
    if command -v brew &> /dev/null; then
        log_success "Homebrew already installed"
        return
    fi
    
    log_info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # Add Homebrew to PATH for current session
    eval "$(/opt/homebrew/bin/brew shellenv)"
    log_success "Homebrew installed"
}

# Install required packages
install_packages() {
    log_info "Installing Homebrew packages..."
    
    # Essential CLI tools
    local formulas=(
        "chruby"
        "coreutils" 
        "docker-compose"
        "aws-cdk"
        "awscli"
        "exercism"
        "gh"
        "powerlevel10k"
        "zsh-autosuggestions"
        "zsh-syntax-highlighting"
    )
    
    # GUI applications
    local casks=(
        "1password-cli"
        "ghostty"
        "kitty"
        "docker-desktop"
        "firefox"
        "caffeine"
    )
    
    for formula in "${formulas[@]}"; do
        if brew list "$formula" &>/dev/null; then
            log_info "$formula already installed"
        else
            log_info "Installing $formula..."
            brew install "$formula"
        fi
    done
    
    for cask in "${casks[@]}"; do
        if brew list --cask "$cask" &>/dev/null; then
            log_info "$cask already installed"
        else
            log_info "Installing $cask..."
            brew install --cask "$cask"
        fi
    done
    
    log_success "Package installation completed"
}

# Install ruby-install (for chruby Ruby management)
install_ruby_install() {
    if command -v ruby-install &> /dev/null; then
        log_success "ruby-install already available"
        return
    fi
    
    log_info "Installing ruby-install..."
    brew install ruby-install
    log_success "ruby-install installed"
}

# Clone the configuration repository
clone_repo() {
    local repo_dir="$HOME/.macos-setup"
    
    if [[ -d "$repo_dir" ]]; then
        log_info "Configuration repo already exists, updating..."
        cd "$repo_dir" && git pull
    else
        log_info "Cloning configuration repository..."
        git clone https://github.com/rjamestaylor/macos-setup.git "$repo_dir"
    fi
    
    log_success "Configuration repository ready"
}

# Deploy dotfiles
deploy_dotfiles() {
    local repo_dir="$HOME/.macos-setup"
    
    log_info "Deploying configuration files..."
    
    # Create necessary directories
    mkdir -p "$HOME/.config/ghostty" "$HOME/.ssh" "$HOME/.aws"
    
    # Copy configuration files with backup
    local files=(
        ".zshrc"
        ".zprofile" 
        ".p10k.zsh"
        ".gitconfig"
        ".config/ghostty/config"
        ".ssh/config"
        ".aws/config"
        ".aws/credentials"
    )
    
    for file in "${files[@]}"; do
        local source_file="$repo_dir/dotfiles/$file"
        local target_file="$HOME/$file"
        
        if [[ -f "$source_file" ]]; then
            # Backup existing file
            if [[ -f "$target_file" ]]; then
                log_info "Backing up existing $file"
                cp "$target_file" "$target_file.backup.$(date +%Y%m%d_%H%M%S)"
            fi
            
            # Copy new file
            log_info "Deploying $file"
            cp "$source_file" "$target_file"
            
            # Set proper permissions for SSH config
            if [[ "$file" == ".ssh/config" ]]; then
                chmod 600 "$target_file"
            fi
        else
            log_warning "Source file $source_file not found, skipping"
        fi
    done
    
    log_success "Dotfiles deployment completed"
}

# Setup 1Password CLI
setup_1password() {
    log_info "Setting up 1Password CLI..."
    
    # Check if 1Password CLI is available
    if ! command -v op &> /dev/null; then
        log_error "1Password CLI not found. Please install it first."
        return 1
    fi
    
    log_warning "IMPORTANT: You need to sign in to 1Password CLI manually:"
    log_info "1. Run: op signin"
    log_info "2. Follow the prompts to authenticate"
    log_info "3. Your secrets will be available via 'op read' commands"
    
    # Test if already signed in
    if op whoami &>/dev/null; then
        log_success "1Password CLI already authenticated"
        
        # Test secret access
        log_info "Testing secret access..."
        if op read "op://Personal/Jekyll GitHub Token/credential" &>/dev/null; then
            log_success "1Password secrets accessible"
        else
            log_warning "Could not access secrets. You may need to:"
            log_info "1. Check your vault name (currently using 'Personal')"
            log_info "2. Verify your secrets are stored correctly"
        fi
    else
        log_warning "Please sign in to 1Password CLI after setup completes"
    fi
}

# Install Ruby with chruby
setup_ruby() {
    log_info "Setting up Ruby environment..."
    
    # Check if Ruby 3.4.1 is available
    if chruby | grep -q "ruby-3.4.1"; then
        log_success "Ruby 3.4.1 already available"
    else
        log_info "Ruby 3.4.1 not found. Install with:"
        log_info "ruby-install ruby 3.4.1"
        log_info "Then run: chruby ruby-3.4.1"
    fi
}

# Final setup instructions
show_final_instructions() {
    log_success "Setup completed!"
    log_info ""
    log_info "Next steps:"
    log_info "1. Restart your terminal or run: source ~/.zshrc"
    log_info "2. Sign in to 1Password CLI: op signin"
    log_info "3. If Ruby 3.4.1 is not installed: ruby-install ruby 3.4.1"
    log_info "4. Configure any app-specific settings"
    log_info ""
    log_info "Your configuration files have been backed up with timestamps."
}

# Main setup function
main() {
    log_info "Starting macOS CLI setup..."
    
    check_macos
    install_homebrew
    install_packages
    install_ruby_install
    clone_repo
    deploy_dotfiles
    setup_1password
    setup_ruby
    show_final_instructions
}

# Run main function if script is executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi