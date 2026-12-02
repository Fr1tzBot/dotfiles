# NixOS Hosts and Modules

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

## Modules:
- #### Base
    - basic settings standard across all installs
    - `doas` over `sudo` for root access
    - smartd auto tests and warning notifications
    - `iwd` over `wpa_supplicant` for wifi
    - auto nix cleanup
    - `fritz` user
    - authorized ssh keys
- #### home
    - `home/cli.nix` on every host
    - `home/desktop.nix` added by the desktop module
    - all configs are read-only store links: edit the repo file, then `dfm nixdeploy`
- #### cli
    - installs various command line tools I use
    - patched viu for real images in terminal
- #### dev
    - installs language servers for neovim
- #### desktop
    - installs gui apps I use
    - pipewire for audio
    - sets up niri session with noctalia shell
- ### mesa
    - several pinned aurora-silicon packages needed to make touchID work
    - to be packaged seperately later (see issue #19)
