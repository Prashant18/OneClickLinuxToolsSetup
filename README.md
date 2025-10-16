# OneClickLinuxToolsSetup

This repository provides a simple, battle-tested script to set up Zsh with Oh My Zsh and essential plugins on Amazon Linux 2023 EC2 instances.

## Features
- Installs Zsh, Oh My Zsh, and Robby Russell theme.
- Adds autocomplete, suggestions, syntax highlighting, and Git plugins.
- Self-healing with retries for installations and clones.
- Configures for the current user (e.g., ec2-user).
- Changes default shell to Zsh.

## Usage
Run the script via:
```
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Prashant18/OneClickLinuxToolsSetup/main/install.sh)"
```
Log out and log back in to use Zsh.

## Requirements
- Amazon Linux 2023 (AL2023) on EC2.
- Run as the user you want to configure (e.g., ec2-user).

## Notes
- Script is idempotent: safe to run multiple times.
- For all users, run per-user or modify for system-wide.

## License
MIT
