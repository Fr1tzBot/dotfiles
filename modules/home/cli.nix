{pkgs, ...}: {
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
        ".ssh/restic_backup_key.pub".source = ../../ssh/restic_backup_key.pub;

        "bin" = {
            source = builtins.path {
                name = "bin";
                path = ../../bin;
                filter = path: _type: !(builtins.elem (baseNameOf path) ["backup" "dfm-deploy" "obsidiansync" "update"]);
            };
            recursive = true;
        };
    };
    programs.tealdeer.enable = true;
    programs.btop = {
        enable = true;
        settings = {
            theme_background = false;
            update_ms = 300;
            proc_sorting = "cpu direct";
            io_mode = true;
            net_auto = false;
        };
    };
    programs.gh = {
        enable = true;
        # .gitconfig is a plain file from the repo, so gh's credential helper has nowhere to go
        gitCredentialHelper.enable = false;
        settings = {
            git_protocol = "https";
            aliases.co = "pr checkout";
        };
    };
    services.tldr-update.period = "daily";
    systemd.user.services.nvim-pack-update = {
        Unit.Description = "Update Neovim plugins (vim.pack)";
        Service = {
            Type = "oneshot";
            Environment = ["PATH=${pkgs.git}/bin:${pkgs.coreutils}/bin"];
            ExecStart = ''${pkgs.neovim}/bin/nvim --headless "+lua vim.pack.update(nil, { force = true })" +qa'';
        };
    };
    systemd.user.timers.nvim-pack-update = {
        Unit.Description = "Update Neovim plugins (vim.pack)";
        Timer = {
            OnCalendar = "daily";
            Persistent = true;
            RandomizedDelaySec = "1h";
        };
        Install.WantedBy = ["timers.target"];
    };
    xdg.configFile = {
        "fastfetch/config.jsonc".source = ../../fastfetch/config.jsonc;
        "cava/config".source = ../../cava/config;
        "git/ignore".source = ../../git/ignore;
        "nvim/init.lua".source = ../../nvim/init.lua;
    };
}
