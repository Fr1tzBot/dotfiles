{config, ...}: let
    bare_metal = !config.boot.isContainer;
in {
    sops.secrets = {
        restic_password.sopsFile = ../../secrets/common.yaml;
        restic_ssh_key.sopsFile = ../../secrets/common.yaml;
    };
    services.earlyoom = {
        enable = true;
        enableNotifications = true;
    };
    services.fstrim.enable = bare_metal;
    services.fwupd.enable = bare_metal;

    #Node Exporter for all machines to grafana on server
    services.prometheus.exporters.node = {
        enable = true;
        port = 9100;
        enabledCollectors = ["systemd" "processes"];
        openFirewall = false;
    };
    #Process Exporter for per-program CPU/memory, grouped by program name
    services.prometheus.exporters.process = {
        enable = true;
        port = 9256;
        openFirewall = false;
        # smaps is unreadable for other users' processes (always 0); per-thread series are mostly noise
        extraFlags = ["--gather-smaps=false" "--threads=false"];
        settings.process_names = [
            {
                name = "{{.Comm}}";
                cmdline = [".+"];
            }
        ];
    };
    # Home network only
    networking.firewall.extraCommands = ''
        iptables -A nixos-fw -p tcp -s 192.168.1.0/24 --dport 9100 -j nixos-fw-accept
        iptables -A nixos-fw -p tcp -s 192.168.1.0/24 --dport 9256 -j nixos-fw-accept
    '';

    #Automatic Restic Backups to server
    services.restic.backups.rex = {
        repository = "sftp:fritz@rex.lan:/media/4tbRaid/Backups/${config.networking.hostName}";
        passwordFile = config.sops.secrets.restic_password.path;
        extraOptions = [
            "sftp.command='ssh fritz@rex.lan -i ${config.sops.secrets.restic_ssh_key.path} -s sftp'"
        ];
        initialize = true;
        paths = ["/home" "/etc"];
        exclude = [
            "/home/*/.cache"
            "/home/*/.local/share/Trash"
            "/home/fritz/mnt"
        ];
        timerConfig = {
            OnCalendar = "daily";
            Persistent = true;
            RandomizedDelaySec = "1h";
        };
        pruneOpts = ["--keep-within 30d" "--keep-monthly 12"];
    };
    services.smartd = {
        enable = bare_metal;
        defaults.monitored = "-a -o on -S on -n standby,q -W 4,45,60 -s (S/../.././02|L/../01/./03) ";
        notifications.systembus-notify.enable = true;
    };
    programs.git = {
        enable = true;
        config.safe.directory = "/home/fritz/Documents/dotfiles";
    };
    programs.ssh.knownHosts.rex = {
        hostNames = ["rex.lan" "rex.local"];
        publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEcAdxxFsSQ/C8bwrAOIJPmB0GFI441yLg5VlpEUtZ31";
    };
    zramSwap.enable = bare_metal;
}
