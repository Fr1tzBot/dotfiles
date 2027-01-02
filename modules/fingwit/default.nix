# Fingwit fingerprint enrollment GUI (#56). Not part of any shared module: import it from the hosts that use it.
# package.nix and the patch are copied from Ghaf: https://github.com/tiiuae/ghaf/tree/main/packages/pkgs-by-name/fingwit
# Temporary until https://github.com/NixOS/nixpkgs/pull/529539 lands; the warning below fires once it has.
{
    lib,
    pkgs,
    ...
}: {
    environment.systemPackages = [(pkgs.callPackage ./package.nix {})];
    warnings = lib.optional (pkgs ? fingwit) ''
        fingwit is now in nixpkgs (${pkgs.fingwit.version}): delete modules/fingwit, drop its import, and add pkgs.fingwit to environment.systemPackages instead.
    '';
}
