{config, ...}: let
    bare_metal = !config.boot.isContainer;
in {
    boot.loader.systemd-boot.enable = bare_metal;
    boot.loader.systemd-boot.configurationLimit = 5;
    boot.loader.timeout = 1;
}
