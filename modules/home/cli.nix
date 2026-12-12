{...}: {
    home.stateVersion = "26.05";

    home.file = {
        ".bashrc".source = ../../bash/.bashrc;
        ".bash_profile".source = ../../bash/.bash_profile;
        ".bash_aliases".source = ../../bash/.bash_aliases;
        ".dir_colors".source = ../../bash/.dir_colors;
        ".hushlogin".source = ../../bash/.hushlogin;
        ".launchscripts".source = ../../bash/.launchscripts;
        ".gitconfig".source = ../../git/.gitconfig;
        ".ssh/config".source = ../../ssh/.ssh/config;
        ".ssh/authorized_keys".source = ../../ssh/.ssh/authorized_keys;

        "bin" = {
            source = builtins.path {
                name = "bin";
                path = ../../bin;
                filter = path: _type: baseNameOf path != "backup";
            };
            recursive = true;
        };
    };
    programs.tealdeer.enable = true;
    services.tldr-update.period = "daily";
    xdg.configFile = {
        "fastfetch/config.jsonc".source = ../../fastfetch/config.jsonc;
        "cava/config".source = ../../cava/config;
        "nvim/init.lua".source = ../../nvim/init.lua;
    };
}
