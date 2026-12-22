{
    inputs,
    lib,
    pkgs,
    ...
}: {
    hardware.bluetooth.enable = true;
    hardware.graphics.enable = true;

    programs.niri.enable = true;
    # libinput 1.33.0 aborts the compositor (tp_tap_handle_state: `tp->tap.nfingers_down <= tp->nfingers_down`)
    # when a former palm goes back to hovering, e.g. on tap resume after dwt. Fixed upstream in 1.33.1
    # (libinput#1389, MR !1574). Only niri links libinput here, so patch its copy rather than rebuild the world;
    # the version guard turns this into a no-op once nixpkgs ships 1.33.1, and the warning below says so.
    warnings = lib.optional (pkgs.libinput.version != "1.33.0") ''
        libinput is now ${pkgs.libinput.version}: the niri libinput tap-crash patch in
        modules/desktop/session.nix no longer applies. Remove the programs.niri.package override.
    '';
    programs.niri.package = inputs.niri-git.packages.${pkgs.stdenv.hostPlatform.system}.niri.override {
        libinput = pkgs.libinput.overrideAttrs (old: {
            patches =
                (old.patches or [])
                ++ lib.optional (old.version == "1.33.0") (pkgs.fetchpatch {
                    name = "libinput-hovering-former-palm-tap.patch";
                    url = "https://gitlab.freedesktop.org/libinput/libinput/-/commit/f3260513579a30495c2234e98864435428dbeab9.patch";
                    hash = "sha256-9WLlcDJe6ruNMbOICio3JdwpsO6/P63R2by52DMX4So=";
                });
        });
    };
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
