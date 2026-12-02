# dotfiles

This repo contains my dotfiles for my linux, macos, and android systems. All CLI configs will work anywhere with bash, but GUI/desktop configs use NixOS.

## Installation
CLI configs can be installed by running the deploy script with `./bin/dfm-deploy` or with `./bin/dfm-nixdeploy` on nixos.

NixOS GUI configuration can be built and installed with `./bin/dfm-nixdeploy`

## Updating
Once Dotfiles have been installed, you can update them with:

`dfm update` to pull the latest version from git

followed by `dfm deploy` to copy over the new files

the `update` script updates package managers and other tools for various systems. `update --list` to see which ones are supported on your system.

## Features:
- DFM (DotFile Manager):
    - `update` pulls the latest dotfiles from github
    - `deploy` deploys CLI configurations
    - `nixdeploy` deploys both CLI and desktop configurations on nixos
- CLI Program Support:
    - bash - aliases, various cli scripts, and PATH management for brew
    - cava - color gradient configuration
    - fastfetch - info customization and battery info
    - neovim - various language servers, nvim plugin management
- Nix Hosts:
    - antilles - thin client home desktop
    - botzRus2 - main laptop
    - huyang - octoprint server
    - jesse - remote build LXC
    - kickback - cloud-replacement service LXC

