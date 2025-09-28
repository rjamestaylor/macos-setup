# Minimal Zsh Configuration (No Oh My Zsh)
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Environment variables
export TERM=xterm-256color

# History configuration
export HIST_STAMPS="yyyy-mm-dd"
export HISTSIZE=1000000
export SAVEHIST=1000000
setopt HIST_VERIFY
setopt SHARE_HISTORY
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt HIST_IGNORE_DUPS

# Zsh options
setopt AUTO_CD
setopt CORRECT
setopt MENU_COMPLETE

# Load Powerlevel10k theme
source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme

# Load zsh plugins
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Ruby environment (chruby)
source /opt/homebrew/opt/chruby/share/chruby/chruby.sh
source /opt/homebrew/opt/chruby/share/chruby/auto.sh
chruby ruby-3.4.1 # run chruby to see actual version

# 1Password integration - silent during shell init
op_setup() {
    # Only attempt if op command is available
    if ! command -v op &>/dev/null; then
        return 1
    fi
    
    # Try to read secrets directly (app integration should work even if whoami fails)
    local jekyll_token=$(op read "op://Personal/Jekyll GitHub Token/credential" 2>/dev/null || echo "")
    local exercism_token=$(op read "op://Personal/Exercism API/credential" 2>/dev/null || echo "")
    
    # Export if we got valid tokens
    if [[ -n "$jekyll_token" ]]; then
        export JEKYLL_GITHUB_TOKEN="$jekyll_token"
    fi
    
    if [[ -n "$exercism_token" ]]; then
        export EXERCISM_TOKEN="$exercism_token"
    fi
}

# Helper function to manually authenticate and load secrets
op_auth() {
    if ! command -v op &>/dev/null; then
        echo "1Password CLI not installed. Install with: brew install --cask 1password-cli"
        return 1
    fi
    
    if op signin; then
        op_setup
        echo "✅ 1Password secrets loaded"
    fi
}

# Check 1Password status (silent command)
op_status() {
    if ! command -v op &>/dev/null; then
        echo "1Password CLI: Not installed"
        return 1
    fi
    
    if op whoami &>/dev/null; then
        echo "1Password CLI: ✅ Authenticated"
        if [[ -n "$JEKYLL_GITHUB_TOKEN" ]]; then
            echo "Secrets: ✅ Loaded"
        else
            echo "Secrets: ❌ Not loaded (run 'op_auth')"
        fi
    else
        echo "1Password CLI: ❌ Not authenticated (run 'op_auth')"
    fi
}

# Run 1Password setup (completely silent)
op_setup &>/dev/null

# Load Powerlevel10k configuration
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh