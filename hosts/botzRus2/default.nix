{pkgs, ...}: {
    imports = [
        ./asahi.nix
        ./hardware-configuration.nix
    ];
    mesa.auroraTouchId.enable = true;
    networking.hostName = "botzRus2";
    environment.systemPackages = [pkgs.prusa-slicer];
    system.stateVersion = "26.05"; # Don't mess with this alr bud
}
