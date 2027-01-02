{pkgs, ...}: {
    environment.systemPackages = with pkgs; [
        alejandra
        asm-lsp
        bash-language-server
        clang-tools
        claude-code
        fd
        gcc
        gh
        gnumake
        jdt-language-server
        lua-language-server
        matlab-language-server
        nixd
        python314Packages.python-lsp-server
        rust-analyzer
        shellcheck
        slang-server
        tree-sitter
        verible
    ];
}
