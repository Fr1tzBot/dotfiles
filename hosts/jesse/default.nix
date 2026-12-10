{modulesPath, ...}: {
    imports = ["${modulesPath}/virtualisation/proxmox-lxc.nix"];

    networking.hostName = "jesse";
    proxmoxLXC.manageHostName = true;
    system.stateVersion = "26.11";

    users.users.agent = {
        isNormalUser = true;
        extraGroups = ["networkmanager" "wheel"];
    };

    nix.settings = {
        trusted-users = ["fritz"];
        extra-platforms = ["aarch64-linux"];
    };

    # Remote builder: nix-ssh may only run `nix-daemon --stdio` (ForceCommand). Trusted, so clients holding
    # these keys have full control of this Nix store.
    nix.sshServe = {
        enable = true;
        protocol = "ssh-ng";
        write = true;
        trusted = true;
        keys = [(builtins.readFile ../../ssh/nix-builder-antilles.pub)];
    };
}
