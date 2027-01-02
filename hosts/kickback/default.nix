{modulesPath, ...}: {
    imports = ["${modulesPath}/virtualisation/proxmox-lxc.nix"];

    networking.hostName = "kickback";
    proxmoxLXC.manageHostName = true;
    system.stateVersion = "26.05";

    # Immich, formerly a docker compose stack (#49). The media stays where docker kept it; on its first start
    # immich rewrote the stored /data/... paths to this location.
    services.immich = {
        enable = true;
        host = "::";
        openFirewall = true;
        mediaLocation = "/media/4tbRaid/Pictures/immich";
    };
}
