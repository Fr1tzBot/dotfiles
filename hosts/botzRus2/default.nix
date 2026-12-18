{pkgs, ...}: {
    imports = [
        ./asahi.nix
        ./hardware-configuration.nix
    ];
    mesa.auroraTouchId.enable = true;
    networking.hostName = "botzRus2";
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [9100];
    environment.systemPackages = [pkgs.prusa-slicer];
    services.tailscale.enable = true;
    sops.defaultSopsFile = ../../secrets/botzRus2.yaml;
    sops.secrets.ssh_id_ed25519 = {
        owner = "fritz";
        mode = "0400";
        path = "/home/fritz/.ssh/id_ed25519";
    };
    system.stateVersion = "26.05"; # Don't mess with this alr bud
}
