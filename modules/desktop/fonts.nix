{pkgs, ...}: {
    fonts.enableDefaultPackages = true;
    fonts.packages = with pkgs; [
        fira-sans
        font-awesome
        nerd-fonts.hack
        nerd-fonts.space-mono
        source-code-pro
    ];
}
