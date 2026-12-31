# Boots a host's own module list in a QEMU VM and checks it comes up: every unit starts, home-manager activates,
# sshd listens, doas.conf parses, plus host-specific services below. Run one with
#   nix build .#checks.x86_64-linux.<host> -L
# qemu-vm.nix replaces the host's file systems, swap and boot loader, so hardware-configuration.nix is inert here.
{
    inputs,
    name,
    modules,
}: let
    # Extra test script per host, after the common checks.
    hostChecks = {
        antilles = ''
            machine.wait_for_unit("greetd.service")
        '';
        huyang = ''
            machine.wait_for_unit("octoprint.service")
            machine.wait_for_open_port(5000)
            machine.succeed("curl -sf -o /dev/null http://127.0.0.1:5000/")
        '';
    };
in {
    name = "${name}-vm";

    node.specialArgs = {inherit inputs;};
    # The hosts set nixpkgs.config (allowUnfree) and overlays themselves.
    node.pkgsReadOnly = false;

    nodes.machine = {
        imports = modules;
        virtualisation = {
            cores = 2;
            memorySize = 4096;
            diskSize = 8192;
        };
    };

    testScript = ''
        machine.wait_for_unit("multi-user.target")
        machine.wait_for_unit("home-manager-fritz.service")
        machine.wait_for_open_port(22)
        machine.succeed("doas -C /etc/doas.conf")

        ${hostChecks.${name} or ""}

        # Units that can only fail in a VM. Any other failed unit fails the test.
        allowed_failures = {
            # Reads wifi.env, which sops-nix renders from secrets; the VM has no age key to decrypt them.
            "NetworkManager-ensure-profiles.service",
            # Exits with "No devices to monitor": QEMU's disks have no SMART.
            "smartd.service",
        }
        failed = "\n".join(
            line for line in machine.succeed("systemctl list-units --failed --plain --no-legend").splitlines()
            if line.split()[0] not in allowed_failures
        )
        if failed:
            machine.log(machine.succeed("systemctl status --failed --no-pager --lines=30 || true"))
            raise Exception(f"failed units:\n{failed}")
    '';
}
