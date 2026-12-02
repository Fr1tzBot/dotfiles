{...}: {
    imports = [
        ../base
        ./apps.nix
        ./audio.nix
        ./fonts.nix
        ./mime.nix
        ./session.nix
    ];
    home-manager.users.fritz.imports = [../../home/desktop.nix];
}
