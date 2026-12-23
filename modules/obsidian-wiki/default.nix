# obsidian-wiki CLI. Not part of any shared module: import it from the hosts that use it.
{pkgs, ...}: {
    environment.systemPackages = [(pkgs.callPackage ./package.nix {})];
}
