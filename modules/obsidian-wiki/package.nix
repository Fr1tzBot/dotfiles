# obsidian-wiki CLI (https://github.com/Ar9av/obsidian-wiki), not in nixpkgs; installed by ./default.nix. The CLI
# is pure stdlib, so the ast/graph/server extras are left out. Bump by changing version and hash
# (nix store prefetch-file on the PyPI sdist).
{
    python3Packages,
    fetchPypi,
}:
python3Packages.buildPythonApplication rec {
    pname = "obsidian-wiki";
    version = "2026.11.7";
    pyproject = true;

    src = fetchPypi {
        pname = "obsidian_wiki";
        inherit version;
        hash = "sha256-YJ2lcarHptvLdeWd4+SqJwbc9EY2zuXENMB5pjvavJ0=";
    };

    build-system = with python3Packages; [hatchling hatch-vcs];

    pythonImportsCheck = ["obsidian_wiki"];
}
