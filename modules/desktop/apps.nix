{
    lib,
    pkgs,
    inputs,
    ...
}: let
    # TEMPORARY: Obsidian Electron fix for older nixpkgs (#16, #30)
    #
    # Electron 45.4.1 breaks Obsidian 1.15.1 (details.frame is undefined in its
    # webRequest handler, so the vault hangs indexing). Newer nixpkgs fixes this
    # by hard-wiring obsidian to electron_43 and dropping its `electron` argument,
    # which is why overriding it unconditionally breaks evaluation on antilles.
    # botzRus2 uses apple-silicon's older nixpkgs, which still takes `electron`,
    # so pass electron_43 only where that argument exists. Delete this once
    # nixpkgs-asahi's obsidian no longer has an `electron` argument.
    obsidian =
        if (lib.functionArgs pkgs.obsidian.override) ? electron
        then pkgs.obsidian.override {electron = pkgs.electron_43;}
        else pkgs.obsidian;
in {
    imports = [inputs.luciole.nixosModules.default];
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
    programs.luciole.enable = true;
    programs.moonlight-qt.enable = true;

    environment.systemPackages = with pkgs; [
        adwaita-icon-theme
        baobab
        ffmpegthumbnailer
        gimp
        gnome-firmware
        lan-mouse
        meld
        mpv
        obsidian
        picard
        prismlauncher
        webcord
        wl-clipboard-rs
    ];

    # lan-mouse (pairing is configured in its GUI)
    networking.firewall.allowedUDPPorts = [4242];

    services.gvfs.enable = true;
    services.udisks2 = {
        enable = true;
        mountOnMedia = true;
    };
}
