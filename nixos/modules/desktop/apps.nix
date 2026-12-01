{
    pkgs,
    inputs,
    ...
}: let
    # Electron 45.4.1 breaks Obsidian: details.frame is undefined in its webRequest
    # handler, so requests hang. Run it on 45.3.2 from a pinned nixpkgs instead (#16).
    pinnedElectron = inputs.nixpkgs-electron-pin.legacyPackages.${pkgs.stdenv.hostPlatform.system}.electron;
in {
    programs.firefox.enable = true;
    programs.foot = {
        enable = true;
        settings = {
            "colors-dark" = {
                alpha = 0.75;
                background = "0A0A0F";
                regular0 = "010101";
            };
        };
    };
    programs.kdeconnect.enable = true;

    environment.systemPackages = with pkgs; [
        adwaita-icon-theme
        baobab
        ffmpegthumbnailer
        gimp
        gnome-firmware
        meld
        mpv
        nautilus
        (obsidian.override {electron = pinnedElectron;})
        webcord
        wl-clipboard-rs
    ];

    services.gvfs.enable = true;
    services.udisks2 = {
        enable = true;
        mountOnMedia = true;
    };
    services.gnome.sushi.enable = true;
    services.gnome.localsearch.enable = true;
    services.gnome.tinysparql.enable = true;
    programs.nautilus-open-any-terminal = {
        enable = true;
        terminal = "foot";
    };
}
