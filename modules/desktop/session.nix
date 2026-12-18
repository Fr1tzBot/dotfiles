{
    inputs,
    lib,
    pkgs,
    ...
}: {
    hardware.bluetooth.enable = true;
    hardware.graphics.enable = true;

    programs.niri.enable = true;
    programs.niri.package = inputs.niri-git.packages.${pkgs.stdenv.hostPlatform.system}.niri;
    programs.obs-studio.enable = true;
    systemd.user.services.niri.enableDefaultPath = false;

    environment.systemPackages = with pkgs; [
        adw-gtk3
        ddcutil
        noctalia
        xdg-user-dirs
    ];

    services.displayManager.noctalia-greeter = {
        enable = true;
        settings = {
            cursor.size = 20;
            keyboard.layout = "us";
        };
        cursorTheme = {
            package = pkgs.adwaita-icon-theme;
            name = "Adwaita";
        };
    };
    security.pam.services.greetd.enableGnomeKeyring = true;
    services.geoclue2.enable = true;
    services.libinput.enable = true;
    services.power-profiles-daemon.enable = true;
    services.upower.enable = true;

    programs.dconf.profiles.user.databases = [
        {
            settings."org/gnome/desktop/interface" = {
                gtk-theme = "adw-gtk3-dark";
                icon-theme = "Adwaita";
                cursor-theme = "Adwaita";
                cursor-size = lib.gvariant.mkInt32 20;
            };
        }
    ];

    xdg.portal = {
        extraPortals = [inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default];
        # Replaces niri's packaged niri-portals.conf as a whole, so its
        # entries are repeated here; only FileChooser differs.
        config.niri = {
            default = ["gnome" "gtk"];
            "org.freedesktop.impl.portal.Access" = ["gtk"];
            "org.freedesktop.impl.portal.Notification" = ["gtk"];
            "org.freedesktop.impl.portal.Secret" = ["gnome-keyring"];
            "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
        };
    };
}
