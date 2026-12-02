{pkgs, ...}: {
    programs.bat.enable = true;
    programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
    };
    programs.lazygit.enable = true;
    programs.nano.enable = false;

    environment.systemPackages = with pkgs; [
        aria2
        btop
        cava
        fastfetch
        htop
        neovim
        nmap
        restic #this should be done with services.restic later
        ripgrep
        tealdeer
        tree
        unzip
        (viu.overrideAttrs (old: {cargoBuildFeatures = ["icy_sixel"];}))
        wget
    ];
}
