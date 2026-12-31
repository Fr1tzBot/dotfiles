{...}: let
    remmina_no_autostart = ''
        [Desktop Entry]
        Version=1.0
        Name=Remmina Applet
        Comment=Connect to remote desktops through the applet menu
        Icon=org.remmina.Remmina
        Exec=remmina -i
        Terminal=false
        Type=Application
        Hidden=true
    '';
in {
    xdg.configFile = {
        "mpv/input.conf".source = ../../mpv/input.conf;
        "mpv/mpv.conf".source = ../../mpv/mpv.conf;
        "niri/config.kdl".source = ../../niri/config.kdl;
        "noctalia/noctalia-config.toml".source = ../../noctalia/noctalia-config.toml;

        "autostart/remmina-applet.desktop" = {
            force = true;
            text = remmina_no_autostart;
        };
    };
    home.file."Pictures/Background.jpg".source = ../../assets/Background.jpg;
    # Replaces the xdg-user-dirs package: defaults match what it wrote, Projects included, and home-manager
    # creates the folders on activation.
    xdg.userDirs = {
        enable = true;
        createDirectories = true;
    };
    services.remmina = {
        enable = true;
        systemdService.enable = false;
    };
}
