{
    lib,
    pkgs,
    inputs,
    ...
}: let
    # TEMPORARY: Obsidian Electron pin (#16)
    #
    # Electron 45.4.1 breaks Obsidian 1.15.1: its webRequest.onBeforeRequest handler
    # reads details.frame.origin, but frame is undefined there, so the handler throws,
    # requests hang, and the vault gets stuck indexing. Obsidian runs on Electron 45.3.2
    # from a pinned nixpkgs until this is fixed upstream.
    #
    # A rebuild warning appears once nixpkgs ships an Electron newer than 45.4.1.
    # To check whether the pin is still needed:
    #   1. Test Obsidian on the current Electron without rebuilding:
    #        cd nixos && NIXPKGS_ALLOW_UNFREE=1 nix run --impure --inputs-from . nixpkgs#obsidian
    #      Broken: "Uncaught Exception TypeError: Cannot read properties of undefined
    #      (reading 'origin')" in the terminal, and the vault never finishes indexing.
    #   2. If it works, remove the pin:
    #        - here: pinnedElectron, brokenElectron, the warning, and the override
    #          (back to plain `obsidian` in systemPackages); drop `lib`/`inputs`
    #          from the args if they're unused
    #        - flake.nix: the nixpkgs-electron-pin input (and the specialArgs lines
    #          if nothing else uses `inputs`)
    #        - run `nix flake lock` to drop it from flake.lock, then rebuild
    #   3. If it's still broken, raise brokenElectron to the new version so the
    #      warning goes quiet until the next Electron release.
    pinnedElectron = inputs.nixpkgs-electron-pin.legacyPackages.${pkgs.stdenv.hostPlatform.system}.electron;
    brokenElectron = "45.4.1";
in {
    warnings = lib.optional (lib.versionOlder brokenElectron pkgs.electron.version) ''
        Obsidian is still pinned to Electron ${pinnedElectron.version} (#16), but nixpkgs now
        has Electron ${pkgs.electron.version}. Test it without the pin (see the comment in
        modules/desktop/apps.nix), then remove the pin or raise brokenElectron.
    '';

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
