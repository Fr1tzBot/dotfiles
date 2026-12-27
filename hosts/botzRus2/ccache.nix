{config, ...}: let
    kernelVersion = "7.3.0"; # the tree's Makefile VERSION.PATCHLEVEL.SUBLEVEL
    # nixos-apple-silicon's linux-asahi recipe (NixOS's common kernel config + their Asahi options) on Aurora's source,
    # with Aurora's own Apple-hardware fragment (arch/arm64/configs/asahi.config) merged over defconfig as the base.
    # The recipe takes no extra arguments, so its buildLinux call is wrapped. No config file is kept here: the config
    # follows nixpkgs and nixos-apple-silicon like linux-asahi's does; the source and the patch stay pinned.
    asahiPkgs = config.hardware.asahi.pkgs;

    # The kernel's C objects go through ccache (programs.ccache's /var/cache/ccache, capped at 4 GB). Each patch change
    # gives the kernel a new hash and nix rebuilds it whole, but with the source path made fixed (below) nearly every
    # object is a hit; Rust objects are not cached. Where the directory is not in the sandbox (CI, or before the first
    # switch without `--option extra-sandbox-paths /var/cache/ccache`), ccache steps aside. `nix-ccache --show-stats`
    # shows the hits.
    ccacheDir = config.programs.ccache.cacheDir;
    kernelStdenv = asahiPkgs.ccacheStdenv.override {
        extraConfig = ''
            export CCACHE_DIR=${ccacheDir}
            export CCACHE_MAXSIZE=4G
            export CCACHE_COMPRESS=1
            export CCACHE_SLOPPINESS=random_seed
            export CCACHE_UMASK=007
            [ -w "$CCACHE_DIR" ] || export CCACHE_DISABLE=1
            # nixpkgs builds the kernel from its source in $dev, a path with the derivation's hash in it, so the hash would
            # be in every command line and every object would miss after any change. Compile the source through a fixed
            # link instead (created once, never replaced, so parallel compiles always find it). __FILE__ is unchanged:
            # the kernel already maps the source prefix away with -fmacro-prefix-map, which is rewritten the same way.
            ksrc="''${dev:-}/lib/modules/${kernelVersion}/source"
            if [ -n "''${dev:-}" ] && [ -n "''${NIX_BUILD_TOP:-}" ] && [ -d "$ksrc" ]; then
                [ -e "$NIX_BUILD_TOP/ksrc" ] || ln -s "$ksrc" "$NIX_BUILD_TOP/ksrc" 2>/dev/null || true
                ccacheArgs=()
                for a in "$@"; do ccacheArgs+=("''${a//"$ksrc"/"$NIX_BUILD_TOP/ksrc"}"); done
                set -- "''${ccacheArgs[@]}"
            fi
        '';
    };
in {
    programs.ccache.enable = true;

    nix.settings = {
        extra-sandbox-paths = [ccacheDir];
    };
}
