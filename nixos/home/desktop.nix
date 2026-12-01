# Home config for desktop hosts, imported by modules/desktop.
{config, ...}: let
    live = path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Documents/dotfiles/${path}";
in {
    xdg.configFile = {
        "mpv/input.conf".source = ../../mpv/input.conf;
        "mpv/mpv.conf".source = ../../mpv/mpv.conf;
        # Live, and file-only: noctalia writes noctalia.kdl and palettes/ next to these.
        "niri/config.kdl".source = live "niri/config.kdl";
        "noctalia/noctalia-config.toml".source = live "noctalia/noctalia-config.toml";
    };
    # noctalia-config.toml points its wallpaper here.
    home.file."Pictures/Background.jpg".source = ../../assets/Background.jpg;
}
