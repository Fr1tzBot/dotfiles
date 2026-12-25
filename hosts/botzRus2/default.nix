{
    lib,
    pkgs,
    ...
}: {
    imports = [
        ./asahi.nix
        ./hardware-configuration.nix
    ];
    mesa.auroraTouchId.enable = true;
    # The ESP is 499 MB and each Aurora entry (63 MB kernel + 26 MB initrd) fills it at 5 entries
    boot.loader.systemd-boot.configurationLimit = lib.mkForce 3;
    networking.hostName = "botzRus2";
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [9100];
    environment.systemPackages = [pkgs.prusa-slicer];
    fileSystems."/media/4tbRaid" = {
        device = "rex.tail8d4bf3.ts.net:/media/4tbRaid";
        fsType = "nfs";
        options = ["x-systemd.automount" "noauto" "x-systemd.idle-timeout=600"];
    };
    environment.sessionVariables.QT_QPA_PLATFORMTHEME = "xdgdesktopportal";
    services.tailscale.enable = true;
    sops.defaultSopsFile = ../../secrets/botzRus2.yaml;
    sops.secrets.ssh_id_ed25519 = {
        owner = "fritz";
        mode = "0400";
        path = "/home/fritz/.ssh/id_ed25519";
    };
    home-manager.users.fritz = {
        home.file.".ssh/id_ed25519.pub".source = ./id_ed25519.pub;
        # Pair new devices here, not in the lan-mouse GUI: this file is read-only
        xdg.configFile."lan-mouse/config.toml".source = ./lan-mouse.toml;
    };
    system.stateVersion = "26.05"; # Don't mess with this alr bud
}
