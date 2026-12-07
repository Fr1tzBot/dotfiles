{pkgs, ...}: {
    imports = [./hardware-configuration.nix];
    environment.systemPackages = [pkgs.spotify];
    boot.kernelPackages = pkgs.linuxPackages_latest;
    boot.loader.efi.canTouchEfiVariables = true;
    networking.hostName = "huyang";
    system.stateVersion = "26.05"; # Don't mess with this alr bud
    hardware.cpu.intel.updateMicrocode = true;
    swapDevices = [
        {
            device = "/swap";
        }
    ];
    services.octoprint = {
        enable = true;
        extraConfig.plugins._disabled = ["softwareupdate"];
        plugins = ps:
            with ps; [
                (buildPythonPackage rec {
                    pname = "gcode_thumbnail_tool";
                    version = "0.1.3";
                    pyproject = true;
                    src = fetchPypi {
                        inherit pname version;
                        hash = "sha256-7HwOKjZ5ersev6RRTABEr/bXI4KLXZC+BnusOk3IRmw=";
                    };
                    build-system = [setuptools];
                    dependencies = [pillow];
                })
                dashboard
                displaylayerprogress
                printtimegenius
                themeify
            ];
    };
    networking.firewall.allowedTCPPorts = [5000];
}
