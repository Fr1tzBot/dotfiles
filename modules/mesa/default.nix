# Native Touch ID for botzRus2, the J313 (M1 MacBook Air), with Aurora's apple_sep driver. Imported from flake.nix for
# botzRus2 only (enabled in hosts/botzRus2): the kernel, m1n1 and calibration path are specific to this machine.
# Knowledge base: mesa-vault, "Native NixOS Touch ID" and "Linux Touch ID recipe".
#
# The kernel and m1n1 sources are the linux-aurora and m1n1-aurora flake inputs, pinned by commit in flake.nix, so
# no update moves them. Bump one deliberately by editing its commit there (and `kernelVersion` below for a new kernel
# release, or m1n1's `cargoHash` if its Cargo.lock changed), then rebuild and check Touch ID. bindgen, libfprint, fprintd and
# aurora-sep-ready come from the nixos-aurora flake input (`aurora` below); `nix flake update` moves them, so bump it
# deliberately too: `nix flake update nixos-aurora`. Its own kernel and bootloader (aura) are not used: they are a
# different tree (aurora-silicon/linux) without key_store_v5 or provision_keybag=0, so this Mac's variant-5 keybag
# would not load and the driver would be free to provision a new one.
#
# Pieces:
#  1. Kernel: omacom/linux-aurora integration/aurora-7.3 with one patch, 0001-apple-sep-t8103-key-store-v5.patch
#     (`key_store_v5=1`: this Mac's identity keybag is variant 5, the T8103 profile assumes the 13.5 key store). Its
#     DTBs (SEP and Mesa nodes) go into boot.bin. Config: generated, as for linux-asahi (see auroraKernel below).
#     The kernel names its GPU driver "aurora", which stock Mesa does not know, so Mesa is Aurora's (nixos-aurora's
#     `mesa`, from Aurora's binary cache) rather than nixpkgs'.
#  2. m1n1: Aurora's fork, unpatched. It forwards /chosen/apfs-preboot-uuid, the SEP's OS identity; without it the
#     master catacomb save/load fails 0x6 (mesa-vault "Why does the master SAVE_CATACOMB fail in Linux").
#  3. apple_sep is loaded by apple-sep.service, once: after the iBootSystemContainer partition exists and only when the
#     seeded keybag and calibration are in /var/lib. provision_keybag=0 always: a second keybag is never created.
#  4. Aurora's userspace from nixos-aurora: libfprint + apple-sep driver, fprintd, with Aurora's desktop integration:
#     Touch ID warmed up at boot before fprintd starts, fprintd resident, fprintd stopped before sleep, short
#     power-button press suspends (the sensor IS the button).
#  5. PAM: fingerprint only where it is asked for (cfg.pamServices); never at greetd/login (the fingerprint can't
#     unlock gnome-keyring) or sshd.
#
# Every enrolment and match writes the device-wide xART store (mesa-vault "xART anti-replay risk"); the user accepted
# that for this Mac on 2026-11-18. Private data (host state, calibration) lives only in /var/lib, never in the store.
{
    config,
    lib,
    pkgs,
    inputs,
    ...
}: let
    cfg = config.mesa.auroraTouchId;
    aurora = inputs.nixos-aurora.packages.${pkgs.stdenv.hostPlatform.system};

    auroraSrc = inputs.linux-aurora;
    kernelVersion = "7.3.0"; # the tree's Makefile VERSION.PATCHLEVEL.SUBLEVEL
    m1n1Src = inputs.m1n1-aurora;

    # libfprint 1.94.100 with the apple-sep driver and fprintd 1.94.5 with Aurora's patches; same UAPI header as the
    # pinned kernel. libfprint's suite (run as nixpkgs' install check) aborts in the sandbox on an unrelated driver,
    # egis_etu905, so it is off, as it was before.
    fprintdAurora = aurora.fprintd.override {
        libfprint = aurora.libfprint.overrideAttrs {doInstallCheck = false;};
    };

    # Aurora's 7.3 tree needs bindgen 0.73.2 with its two layout fixes (stock bindgen drops the alignment of aligned
    # empty C structs, which shifts Rust field offsets; the kernel's layout assertions then stop the build, E0080).
    # nixos-aurora's build carries the same two patches as the pinned tree's tools/aurora-bindgen/patches.
    auroraBindgen = aurora.bindgen;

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
    auroraKernel =
        (asahiPkgs.linux-asahi.override {
            _kernelPatches =
                config.boot.kernelPatches
                ++ [
                    {
                        name = "apple-sep: T8103 variant-5 key store (key_store_v5)";
                        patch = ./patches/0001-apple-sep-t8103-key-store-v5.patch;
                        structuredExtraConfig = with lib.kernel; {
                            # fail the build, not the boot, if the driver ever drops out of the config
                            APPLE_SEP = module;
                            # under COMPAT (32-bit EL0), which Aurora's fragment turns off: M1 cores have no AArch32
                            ARMV8_DEPRECATED = lib.mkForce unset;
                            COMPAT_ALIGNMENT_FIXUPS = lib.mkForce unset;
                            CP15_BARRIER_EMULATION = lib.mkForce unset;
                            # No debug info (as the 7.2 kernel had): nixpkgs' uncompressed DWARF + BTF over the
                            # whole arm64 defconfig fills >29 GB of build dir (ENOSPC in modfinal) and doubles the time.
                            DEBUG_INFO_NONE = yes;
                            DEBUG_INFO = lib.mkForce unset;
                            DEBUG_INFO_DWARF_TOOLCHAIN_DEFAULT = lib.mkForce unset;
                            DEBUG_INFO_REDUCED = lib.mkForce unset;
                            DEBUG_INFO_BTF = lib.mkForce unset;
                            MODULE_ALLOW_BTF_MISMATCH = lib.mkForce unset;
                            SCHED_CLASS_EXT = lib.mkForce unset; # needs BTF
                            NET_SCH_BPF = lib.mkForce unset; # needs BTF
                        };
                    }
                ];
        })
        .kernel
        .override {
            buildLinux = args:
                asahiPkgs.buildLinux (args
                    // {
                        pname = "linux-aurora";
                        stdenv = kernelStdenv;
                        src = auroraSrc;
                        version = kernelVersion;
                        modDirVersion = kernelVersion;
                        defconfig = "defconfig asahi.config";
                        # used for the config generation and the build alike
                        extraMakeFlags = (args.extraMakeFlags or []) ++ ["BINDGEN=${auroraBindgen}/bin/bindgen"];
                    });
        };

    m1n1Aurora = config.hardware.asahi.pkgs.m1n1.overrideAttrs (finalAttrs: old: {
        version = "2.0.0-aurora-${m1n1Src.shortRev}";
        src = m1n1Src;
        cargoDeps = old.passthru.rustPlatform.fetchCargoVendor {
            inherit (finalAttrs) pname version;
            src = "${finalAttrs.src}/rust";
            sourceRoot = "rust";
            hash = "sha256-Rw9xhDAZx1YIiS62fKmSoq8FDZ1JJNhA7p/Wx35R7RQ=";
        };
        # The fork's Python suite tests Aurora's harness tooling: it needs git and clang, and compiles host C programs
        # that nixpkgs' hardening flags turn into -Werror failures. None of it tests the firmware that boots.
        doCheck = false;
        meta = old.meta // {changelog = "https://github.com/omacom/m1n1/commits/${m1n1Src.rev}";};
    });

    # Aurora's readiness check (aurora-sep-ready, GPL-2.0-only, wrapped with its PATH): the first open of
    # /dev/sep-bio restores the enrolled fingerprints; it then waits for the driver's diag attributes to say the
    # sensor attached and the restore ran, and fails with the reason otherwise.
    auroraSepReady = "${aurora.sep}/libexec/aurora-sep-ready";

    # Private state the driver keeps in /var/lib (names from mesa-vault linux19 and Aurora's HOST-STATE.md).
    keybag = "/var/lib/aurora-sep-keybag.bin";
    calibration = "/var/lib/apple-sep-firmware/apple/mesacal-j313.bin"; # DT firmware-name apple/mesacal-j313.bin
    iboot = "/dev/disk/by-partlabel/iBootSystemContainer";
    ibootUnit = "dev-disk-by\\x2dpartlabel-iBootSystemContainer.device";

    # Copy the host state aside before each load: every match re-saves it, and a lost keybag cannot be recreated
    # without risk. Keeps the newest cfg.backups copies, root-only. Restore only the newest one.
    touchid-backup = pkgs.writeShellApplication {
        name = "touchid-backup";
        runtimeInputs = with pkgs; [coreutils findutils];
        text = ''
            umask 077
            dest=/var/lib/touchid-backup
            install -d -m 700 "$dest"
            snap="$dest/$(date -u +%Y%m%dT%H%M%SZ)"
            mkdir "$snap"
            for f in /var/lib/aurora-sep-*.bin /var/lib/apple-sep-*.bin; do
                [ -f "$f" ] && cp -a "$f" "$snap/"
            done
            [ -d /var/lib/fprint ] && cp -a /var/lib/fprint "$snap/fprint"
            # drop all but the newest ${toString cfg.backups}
            find "$dest" -mindepth 1 -maxdepth 1 -type d -name '20*' -print0 | sort -z -r |
                tail -z -n +${toString (cfg.backups + 1)} | xargs -0 -r rm -rf --
            echo "touchid-backup: $snap"
        '';
    };

    touchid-status = pkgs.writeShellApplication {
        name = "touchid-status";
        runtimeInputs = with pkgs; [coreutils systemd gnugrep kmod fprintdAurora];
        text = ''
            echo "== services"
            for u in apple-sep fprintd; do
                printf '  %-16s %s\n' "$u" "$(systemctl is-active "$u.service" || true)"
            done
            echo "== module"
            if grep -q '^apple_sep ' /proc/modules; then echo "  apple_sep loaded"; else echo "  apple_sep NOT loaded"; fi
            if [ -c /dev/sep-bio ]; then echo "  /dev/sep-bio present"; else echo "  /dev/sep-bio absent"; fi
            if [ -s ${keybag} ]; then echo "  keybag present"; else echo "  keybag MISSING (restore from /var/lib/touchid-backup)"; fi
            if [ -s ${calibration} ]; then echo "  calibration present"; else echo "  calibration MISSING (restore from /var/lib/touchid-backup)"; fi
            for d in /sys/bus/platform/devices/*.sep/diag; do
                [ -d "$d" ] || continue
                echo "== diag"
                for a in "$d"/*; do
                    [ -f "$a" ] && [ -r "$a" ] && printf '  %-22s %s\n' "''${a##*/}" "$(head -c 200 "$a" | tr '\n' ' ')"
                done
            done
            echo "== kernel log (this boot)"
            journalctl -k -b --no-pager -o cat 2>/dev/null | grep -E 'apple_sep|apple-sep|Touch ID|xART' | tail -n 25 || true
            echo "== apple-sep.service"
            journalctl -b -u apple-sep.service --no-pager -o cat 2>/dev/null | tail -n 5 || true
            user=''${DOAS_USER:-''${SUDO_USER:-$(id -un)}}
            echo "== fprintd prints for $user"
            fprintd-list "$user" 2>&1 | sed 's/^/  /' || true
        '';
    };
in {
    options.mesa.auroraTouchId = {
        enable = lib.mkEnableOption "Aurora apple_sep Touch ID";

        driverParams = lib.mkOption {
            type = lib.types.str;
            # linux19: stock user 1000, OS UUID from m1n1, variant-5 keybag. Never provision_keybag=1.
            # trusted_keys/filevault_api (new in 7.3, default on) stay off until wanted.
            default = "xart_writes=1 provision_keybag=0 xart_guard=0 key_store_v5=1 trusted_keys=0 filevault_api=0";
            description = "apple_sep module parameters.";
        };

        pamServices = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = ["doas" "polkit-1"];
            example = ["doas" "polkit-1" "noctalia"];
            description = ''
                PAM services that try Touch ID before the password. Add the lock screen's service once known.
                Keep greetd/login off: a fingerprint login cannot unlock gnome-keyring.
            '';
        };

        pamTimeout = lib.mkOption {
            type = lib.types.ints.positive;
            default = 15;
            description = "Seconds pam_fprintd waits for a finger before falling back to the password.";
        };

        powerKeySuspend = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = ''
                The sensor is the power button; a firm press while authenticating is a key press. Make a short press
                suspend (logind's default is power off) and a 5 s hold power off.
            '';
        };

        backups = lib.mkOption {
            type = lib.types.ints.positive;
            default = 10;
            description = "Boot-time copies of the host state kept in /var/lib/touchid-backup.";
        };
    };

    config = lib.mkIf cfg.enable {
        boot.kernelPackages = lib.mkForce (pkgs.linuxPackagesFor auroraKernel);
        boot.m1n1Package = m1n1Aurora;
        programs.ccache.enable = true;

        # Aurora's Mesa knows the kernel's "aurora" GPU driver (stock Mesa only knows "asahi" and falls back to
        # software rendering). nixos-aurora pairs it with its own 7.3 kernel, the same UAPI generation as ours.
        # Its build is in Aurora's cache, signed with the key the nixos-aurora input ships.
        hardware.graphics.package = aurora.mesa;
        nix.settings = {
            extra-substituters = ["https://pkgs.aurorasilicon.org/nixos-aurora/cache"];
            extra-trusted-public-keys = [(lib.removeSuffix "\n" (builtins.readFile "${inputs.nixos-aurora}/keys/cache.pub"))];
            extra-sandbox-paths = [ccacheDir];
        };

        # The driver has a DT alias: keep udev from loading it before /var/lib and the iBootSystemContainer partition
        # are there (it attaches to the enclave once per boot). apple-sep.service loads it by name, which a blacklist
        # does not block.
        boot.blacklistedKernelModules = ["apple_sep"];
        boot.extraModprobeConfig = ''
            options apple_sep ${cfg.driverParams}
        '';
        # Per-device calibration (private, never in the store). The driver loads apple/mesacal-j313.bin at boot and again
        # whenever it re-registers the sensor (each verify). A firmware_class.path= kernel parameter does not work:
        # NixOS's udev activation overwrites /sys/module/firmware_class/parameters/path with the store firmware dir.
        # /lib/firmware is always searched, so link the seeded file there; the kernel reads firmware with its own
        # credentials, so the target stays root-only.
        systemd.tmpfiles.rules = [
            "d /lib/firmware/apple 0755 root root -"
            "L+ /lib/firmware/apple/mesacal-j313.bin - - - - ${calibration}"
        ];

        systemd.services.apple-sep = {
            description = "Apple SEP driver (Touch ID)";
            wantedBy = ["multi-user.target"];
            before = ["fprintd.service"];
            requires = [ibootUnit];
            after = [ibootUnit "local-fs.target" "systemd-tmpfiles-setup.service"];
            unitConfig = {
                RequiresMountsFor = "/var/lib";
                # Seeded state only: without the keybag the driver would come up with no identity (or, with other
                # parameters, make one). Restore it from /var/lib/touchid-backup, then start this unit.
                ConditionPathExists = [keybag calibration iboot];
            };
            path = [pkgs.kmod pkgs.coreutils];
            serviceConfig = {
                Type = "oneshot";
                RemainAfterExit = true;
                ExecStartPre = "${touchid-backup}/bin/touchid-backup";
                # The driver attaches to the enclave once per boot: never reload the module.
                ExecStart = pkgs.writeShellScript "apple-sep-load" ''
                    set -eu
                    grep -q '^apple_sep ' /proc/modules || modprobe apple_sep
                    i=0
                    while [ ! -c /dev/sep-bio ] && [ $i -lt 600 ]; do sleep 0.1; i=$((i + 1)); done
                    [ -c /dev/sep-bio ] || { echo "apple-sep: /dev/sep-bio did not appear in 60 s" >&2; exit 1; }
                    echo "apple-sep: /dev/sep-bio after $((i / 10)) s"
                '';
                # Activate Touch ID and restore its fingerprints before fprintd starts.
                ExecStartPost = auroraSepReady;
                TimeoutStartSec = 150;
            };
        };

        services.fprintd = {
            enable = true;
            package = fprintdAurora;
            # nixpkgs would otherwise add pam_fprintd to every PAM service (greetd, login, sshd, su, passwd, ...).
            enablePam = false;
        };
        systemd.services.fprintd = {
            wants = ["apple-sep.service"];
            after = ["apple-sep.service"];
            serviceConfig = {
                # /dev/sep-bio for the reader (the misc class, since a path rule resolves before the node exists);
                # input devices read-only for the lid switch (the reader is hidden while the lid is closed).
                DeviceAllow = ["/dev/sep-bio rw" "char-input r"];
                # Stay resident: each new start re-probes the reader and the lock screen asks right away.
                ExecStart = ["" "${fprintdAurora}/libexec/fprintd --no-timeout"];
            };
        };

        # A lock screen waiting for a finger when the lid closes keeps fprintd's claim across suspend, and every
        # later session fails until fprintd restarts. Stop it before sleep; D-Bus activation brings it back.
        # (Aurora's aurora-touchid.sleep, omacom/linux#7.)
        systemd.services.fprintd-sleep = {
            description = "Stop fprintd before sleep";
            wantedBy = ["sleep.target"];
            before = ["sleep.target"];
            serviceConfig = {
                Type = "oneshot";
                ExecStart = "-${pkgs.coreutils}/bin/timeout 5 ${pkgs.systemd}/bin/systemctl stop fprintd.service";
            };
        };

        services.logind.settings.Login = lib.mkIf cfg.powerKeySuspend {
            HandlePowerKey = "suspend";
            HandlePowerKeyLongPress = "poweroff";
        };

        security.pam.services = lib.genAttrs cfg.pamServices (_: {
            fprintAuth = true;
            rules.auth.fprintd.args = ["max-tries=3" "timeout=${toString cfg.pamTimeout}"];
        });

        environment.systemPackages = [touchid-status touchid-backup];
    };
}
