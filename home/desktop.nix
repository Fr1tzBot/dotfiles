{...}: {
    xdg.configFile = {
        "mpv/input.conf".source = ../../mpv/input.conf;
        "mpv/mpv.conf".source = ../../mpv/mpv.conf;
        "niri/config.kdl".source = ../../niri/config.kdl;
        "noctalia/noctalia-config.toml".source = ../../noctalia/noctalia-config.toml;
    };
    home.file."Pictures/Background.jpg".source = ../../assets/Background.jpg;
}
