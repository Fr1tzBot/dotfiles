{config, ...}: let
    bare_metal = !config.boot.isContainer;
in {
    # Use the systemd-boot EFI boot loader.
    boot.loader.systemd-boot.enable = bare_metal;
    boot.loader.systemd-boot.configurationLimit = 5;
}
