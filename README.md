# macOS Setup

Automated configuration deployment for macOS CLI environments.

## Quick Start

### One-Line Installation

```bash
curl -fsSL https://raw.githubusercontent.com/rjamestaylor/macos-setup/main/setup.sh | bash
```

### Manual Installation

1. Clone this repository:
   ```bash
   git clone https://github.com/rjamestaylor/macos-setup.git
   cd macos-setup
   ./setup.sh
   ```

## What This Script Does

1. **Installs Homebrew** (if not present)
2. **Installs Essential Packages**:
   - CLI tools: chruby, coreutils, docker-compose, aws-cdk, awscli, exercism, gh
   - Zsh enhancements: powerlevel10k, zsh-autosuggestions, zsh-syntax-highlighting
   - Applications: 1password-cli, ghostty, kitty, docker-desktop, firefox, caffeine
3. **Installs ruby-install** for Ruby version management
4. **Deploys Configuration Files**:
   - Minimal shell configs: `.zshrc`, `.zprofile`, `.p10k.zsh` 
   - Git config: `.gitconfig`
   - Terminal config: Ghostty configuration
   - SSH config with 1Password integration
   - AWS configuration templates
5. **Sets up 1Password CLI** integration
6. **Configures Ruby environment** with chruby

## Post-Installation Steps

1. **Restart your terminal** or run `source ~/.zshrc`
2. **Sign in to 1Password CLI**: `op signin`
3. **Install Ruby** (if needed): `ruby-install ruby 3.4.1`
4. **Configure app-specific settings** as needed

## Configuration Files

All configuration files are stored in the `dotfiles/` directory and include:

- **Minimal shell configuration** - Clean Zsh setup  using only:
  - Powerlevel10k theme
  - Zsh autosuggestions & syntax highlighting
  - 1Password CLI integration
- SSH configuration with 1Password SSH agent
- Git user configuration
- Terminal emulator settings (Ghostty)
- AWS CLI configuration templates

## Security Features

- All secrets are stored in 1Password and referenced via CLI
- SSH keys managed through 1Password SSH agent
- No hardcoded credentials in configuration files
- Automatic backup of existing configuration files

## Configuration Sync

The repository includes a sync facility to keep your system configuration in sync with the repository:

### Quick Status Check
```bash
./test-sync.sh
```
Shows which files have differences without making changes.

### Interactive Sync
```bash
./sync-config.sh
```
For each difference found, you can choose to:
- `y` - Update repository file from system
- `n` - Keep repository file unchanged
- `d` - Show detailed diff of changes
- `s` - Skip this file

The sync script automatically:
- Creates timestamped backups before overwriting
- Handles missing files gracefully
- Uses colored output for better readability
- Shows git status after completion

### Tracked Configuration Files
- Shell: `.zshrc`, `.zprofile`, `.p10k.zsh`
- Git: `.gitconfig`
- Terminal: `.config/ghostty/config`
- Network: `.ssh/config`
- AWS: `.aws/config`

## Manual Configuration

For detailed information about each component, see [CONFIG.md](CONFIG.md).

## Requirements

- macOS (Darwin)
- Internet connection
- 1Password account (for secrets management)

## Troubleshooting

### 1Password CLI Issues
If secrets are not accessible:
1. Ensure you're signed in: `op signin`
2. Check your vault name (script uses 'Personal')
3. Verify secrets are stored with correct item names

### Ruby Issues
If Ruby 3.4.1 is not available:
1. Install ruby-install: `brew install ruby-install`
2. Install Ruby: `ruby-install ruby 3.4.1`
3. Switch to Ruby: `chruby ruby-3.4.1`

### Permission Issues
If you encounter permission errors:
1. Check file permissions in `~/.ssh/`
2. Ensure 1Password SSH agent is properly configured
3. Restart terminal after configuration changes