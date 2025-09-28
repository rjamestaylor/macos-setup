# My Config


### Here's your complete CLI configuration for porting to other macOS machines:

####  Ghostty Configuration

  - Config location: ~/.config/ghostty/config
  - Settings: Copy on select to clipboard, large scrollback, link detection, shell integration,
   custom keybinds

####  Shell Configuration

  - Zsh: ~/.zshrc (5KB with Oh My Zsh setup)
  - Profile: ~/.zprofile (Homebrew environment setup)
  - P10k: ~/.p10k.zsh (Powerlevel10k theme configuration)

####  Key Environment Variables  

- `TERM=xterm-256color`
- `JEKYLL_GITHUB_TOKEN=$(op read "op://Personal/Jekyll GitHub Token/credential")`
- Homebrew paths configured

#### Essential Dot-directories

  - ~/.ssh/ (SSH config, keys)
  - ~/.aws/ (AWS credentials/config)
  - ~/.docker/ (Docker configuration)
  - ~/.config/ (ghostty, kitty, gh, exercism)
  - ~/.oh-my-zsh/ (Zsh framework)
  - ~/.gem/, ~/.rubies/ (Ruby environment)
  - ~/.claude/ (Claude Code settings)

####  Git Configuration

  - ~/.gitconfig: User name/email

####  Key CLI Tools (Homebrew)

*  Formulas: chruby, coreutils, docker-compose, aws-cdk, awscli, exercism, gh, powerlevel10k,
  zsh-autosuggestions, zsh-syntax-highlighting

*  Casks: ghostty, kitty, docker-desktop, firefox, caffeine

####  SSH Configuration

  - Global settings: disabled host key checking, keep-alive settings                                 
  - Custom host: my-vpn setup

####  Configuration Sync Tools

Two scripts are available to manage configuration synchronization:

**test-sync.sh** - Non-interactive overview
- Quickly shows which files have differences
- Displays line counts and sync status
- No changes made to files

**sync-config.sh** - Interactive sync facility
- Detects differences between system and repository files
- Interactive prompts for each difference:
  - `y` - Update repository from system
  - `n` - Keep repository file unchanged
  - `d` - Show detailed unified diff
  - `s` - Skip this file
- Creates timestamped backups before changes
- Colored output for better readability
- Shows git status after completion

**Tracked Files:**
- Shell: `.zshrc`, `.zprofile`, `.p10k.zsh`
- Git: `.gitconfig`
- Terminal: `.config/ghostty/config`
- SSH: `.ssh/config`
- AWS: `.aws/config`

**Usage:**
```bash
# Quick check
./test-sync.sh

# Interactive sync
./sync-config.sh

# After sync, review and commit
git status
git diff
git add . && git commit -m "Update config from system"
```

####  The main files to copy:
~/.zshrc, ~/.zprofile, ~/.p10k.zsh, ~/.config/ghostty/config, ~/.ssh/config, ~/.gitconfig
