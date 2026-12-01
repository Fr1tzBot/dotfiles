{config, ...}: let
    # Live link: points straight at the repo checkout, so edits apply without a rebuild.
    live = path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Documents/dotfiles/${path}";
in {
    home.stateVersion = "26.05";

    home.file.".gitconfig".source = live "git/.gitconfig";
    xdg.configFile."fastfetch".source = ../../fastfetch;
}
