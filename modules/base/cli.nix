{pkgs, ...}: {
    programs.bat.enable = true;
    programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
    };
    programs.lazygit = {
        enable = true;
        settings.update.method = "never";
    };
    programs.nano.enable = false;

    environment.systemPackages = with pkgs; [
        aria2
        btop
        cava
        fastfetch
        htop
        neovim
        nmap
        ripgrep
        tree
        unzip
        viu
        wget
    ];
}
