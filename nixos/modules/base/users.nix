{...}: {
    users.users.fritz = {
        isNormalUser = true;
        extraGroups = ["networkmanager" "wheel" "dialout" "video"];
        openssh.authorizedKeys.keyFiles = [../../../ssh/.ssh/authorized_keys];
    };
}
