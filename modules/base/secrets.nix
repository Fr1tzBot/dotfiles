{...}: {
    sops = {
        defaultSopsFormat = "yaml";
        age.keyFile = "/var/lib/sops-nix/key.txt";
        age.sshKeyPaths = [];
        gnupg.sshKeyPaths = [];
    };
}
