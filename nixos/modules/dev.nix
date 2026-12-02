{pkgs, ...}: {
    environment.systemPackages = with pkgs; [
        alejandra
        asm-lsp
        bash-language-server
        clang-tools
        claude-code
        jdt-language-server
        lua-language-server
        matlab-language-server
        nil
        python314Packages.python-lsp-server
        rust-analyzer
        shellcheck
        slang-server
        verible
    ];
}
