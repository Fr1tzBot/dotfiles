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
    - `audit` lists files and state on a nixos host that the flake does not declare (`/etc`, stray root dirs, undeclared users and orphaned `/home` folders, `/var/lib` state no service claims, iwd networks joined by hand, docker containers outside oci-containers, home files not linked by home-manager, imperative nix profiles, channels and flatpaks). `dfm audit -h` for sections; run as `doas ~/bin/dfm audit` to include root-only paths (root's PATH has no `~/bin`)
- CLI Program Support:
    - bash - aliases, various cli scripts, and PATH management for brew
    - cava - color gradient configuration
    - fastfetch - info customization and battery info
    - neovim - various language servers, nvim plugin management

## Hosts:
- antilles - standard desktop config
- botzRus2:
    - standard desktop config
    - +widevine DRM configuration
    - +nixos-asahi-silicon base
    - +mesa module
- huyang - standard desktop config + octoprint server
- jesse - LXC base config, standard cli config plus aarch64 support
- kickback - LXC base config, standard cli config plus docker

## NixOS Modules:
- #### Base
    - basic settings standard across all installs
    - `doas` over `sudo` for root access
    - smartd auto tests and warning notifications
    - `iwd` over `wpa_supplicant` for wifi
    - auto nix cleanup
    - `fritz` user
    - authorized ssh keys
    - installs various command line tools I use
    - patched viu for real images in terminal
- #### home
    - `modules/home/cli.nix` on every host
    - `modules/home/desktop.nix` added by the desktop module
    - all configs are read-only store links: edit the repo file, then `dfm nixdeploy`
- #### dev
    - installs language servers for neovim
- #### desktop
    - installs gui apps I use
    - pipewire for audio
    - sets up niri session with noctalia shell
- #### obsidian-wiki
    - packages the [obsidian-wiki](https://github.com/Ar9av/obsidian-wiki) CLI, which is not in nixpkgs
    - not in any shared module: add `./modules/obsidian-wiki` to a host's modules in `flake.nix` to install it
- ### mesa
    - several pinned aurora-silicon packages needed to make touchID work
    - to be packaged seperately later (see issue #19)
