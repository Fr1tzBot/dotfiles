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

    # Grocy at http://kickback.lan:9283 (#66). LAN only: no ACME/TLS. Its state is one SQLite file in /var/lib/grocy.
    services.grocy = {
        enable = true;
        hostName = "kickback.lan";
        nginx.enableSSL = false;
        settings.calendar.firstDayOfWeek = 1; # Monday
    };
    # 9283 is the port grocy's common docker images publish
    services.nginx.virtualHosts."kickback.lan".listen = [
        {
            addr = "0.0.0.0";
            port = 9283;
        }
        {
            addr = "[::]";
            port = 9283;
        }
    ];
    networking.firewall.allowedTCPPorts = [9283];
    # Unlike Immich (nightly dumps to the RAID), grocy has no backup of its own
    services.restic.backups.rex.paths = ["/var/lib/grocy"];
}
