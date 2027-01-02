{
    lib,
    modulesPath,
    pkgs,
    ...
}: {
    imports = ["${modulesPath}/virtualisation/proxmox-lxc.nix"];

    networking.hostName = "kickback";
    proxmoxLXC.manageHostName = true;
    system.stateVersion = "26.05";

    environment.systemPackages = with pkgs; [
        docker-compose
    ];

    virtualisation.docker = {
        enable = true;
        autoPrune.enable = true;
    };

    # Immich, replacing the docker compose stack in /opt/immich (#49). The media stays where docker kept it; on its
    # first start immich rewrites the stored /data/... paths to this location.
    services.immich = {
        enable = true;
        host = "::";
        openFirewall = true;
        mediaLocation = "/media/4tbRaid/Pictures/immich";
    };

    # MIGRATION ONLY (#49), remove after the cutover: keep immich from starting until the old database has been
    # restored, so it never initialises an empty one or collides with the docker stack on port 2283.
    systemd.services.immich-server.wantedBy = lib.mkForce [];
    systemd.services.immich-machine-learning.wantedBy = lib.mkForce [];
}
