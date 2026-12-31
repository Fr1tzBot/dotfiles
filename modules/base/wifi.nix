{
    config,
    lib,
    ...
}: let
    cfg = config.dotfiles.wifi;
    secret = config.sops.placeholder;

    eduroamServerDomain = "www.login.mtu.edu";
    eduroamAnonymousIdentity = "anonymous@mtu.edu";

    eduroamCa = ''
        -----BEGIN CERTIFICATE-----
        MIIF3jCCA8agAwIBAgIQAf1tMPyjylGoG7xkDjUDLTANBgkqhkiG9w0BAQwFADCB
        iDELMAkGA1UEBhMCVVMxEzARBgNVBAgTCk5ldyBKZXJzZXkxFDASBgNVBAcTC0pl
        cnNleSBDaXR5MR4wHAYDVQQKExVUaGUgVVNFUlRSVVNUIE5ldHdvcmsxLjAsBgNV
        BAMTJVVTRVJUcnVzdCBSU0EgQ2VydGlmaWNhdGlvbiBBdXRob3JpdHkwHhcNMTAw
        MjAxMDAwMDAwWhcNMzgwMTE4MjM1OTU5WjCBiDELMAkGA1UEBhMCVVMxEzARBgNV
        BAgTCk5ldyBKZXJzZXkxFDASBgNVBAcTC0plcnNleSBDaXR5MR4wHAYDVQQKExVU
        aGUgVVNFUlRSVVNUIE5ldHdvcmsxLjAsBgNVBAMTJVVTRVJUcnVzdCBSU0EgQ2Vy
        dGlmaWNhdGlvbiBBdXRob3JpdHkwggIiMA0GCSqGSIb3DQEBAQUAA4ICDwAwggIK
        AoICAQCAEmUXNg7D2wiz0KxXDXbtzSfTTK1Qg2HiqiBNCS1kCdzOiZ/MPans9s/B
        3PHTsdZ7NygRK0faOca8Ohm0X6a9fZ2jY0K2dvKpOyuR+OJv0OwWIJAJPuLodMkY
        tJHUYmTbf6MG8YgYapAiPLz+E/CHFHv25B+O1ORRxhFnRghRy4YUVD+8M/5+bJz/
        Fp0YvVGONaanZshyZ9shZrHUm3gDwFA66Mzw3LyeTP6vBZY1H1dat//O+T23LLb2
        VN3I5xI6Ta5MirdcmrS3ID3KfyI0rn47aGYBROcBTkZTmzNg95S+UzeQc0PzMsNT
        79uq/nROacdrjGCT3sTHDN/hMq7MkztReJVni+49Vv4M0GkPGw/zJSZrM233bkf6
        c0Plfg6lZrEpfDKEY1WJxA3Bk1QwGROs0303p+tdOmw1XNtB1xLaqUkL39iAigmT
        Yo61Zs8liM2EuLE/pDkP2QKe6xJMlXzzawWpXhaDzLhn4ugTncxbgtNMs+1b/97l
        c6wjOy0AvzVVdAlJ2ElYGn+SNuZRkg7zJn0cTRe8yexDJtC/QV9AqURE9JnnV4ee
        UB9XVKg+/XRjL7FQZQnmWEIuQxpMtPAlR1n6BB6T1CZGSlCBst6+eLf8ZxXhyVeE
        Hg9j1uliutZfVS7qXMYoCAQlObgOK6nyTJccBz8NUvXt7y+CDwIDAQABo0IwQDAd
        BgNVHQ4EFgQUU3m/WqorSs9UgOHYm8Cd8rIDZsswDgYDVR0PAQH/BAQDAgEGMA8G
        A1UdEwEB/wQFMAMBAf8wDQYJKoZIhvcNAQEMBQADggIBAFzUfA3P9wF9QZllDHPF
        Up/L+M+ZBn8b2kMVn54CVVeWFPFSPCeHlCjtHzoBN6J2/FNQwISbxmtOuowhT6KO
        VWKR82kV2LyI48SqC/3vqOlLVSoGIG1VeCkZ7l8wXEskEVX/JJpuXior7gtNn3/3
        ATiUFJVDBwn7YKnuHKsSjKCaXqeYalltiz8I+8jRRa8YFWSQEg9zKC7F4iRO/Fjs
        8PRF/iKz6y+O0tlFYQXBl2+odnKPi4w2r78NBc5xjeambx9spnFixdjQg3IM8WcR
        iQycE0xyNN+81XHfqnHd4blsjDwSXWXavVcStkNr/+XeTWYRUc+ZruwXtuhxkYze
        Sf7dNXGiFSeUHM9h4ya7b6NnJSFd5t0dCy5oGzuCr+yDZ4XUmFF0sbmZgIn/f3gZ
        XHlKYC6SQK5MNyosycdiyA5d9zZbyuAlJQG03RoHnHcAP9Dc1ew91Pq7P8yF1m9/
        qS3fuQL39ZeatTXaw2ewh0qpKJ4jjv9cJ2vhsE/zB+4ALtRZh8tSQZXq9EfX7mRB
        VXyNWQKV3WKdwrnuWih0hKWbt5DHDAff9Yk2dDLWKMGwsAvgnEzDHNb842m1R0aB
        L6KCq9NjRHDEjf8tM7qtj3u1cIiuPhnPQCjY/MiQu12ZIvVS5ljFH4gxQ+6IHdfG
        jjxDah2nGN59PRbxYvnKkKj9
        -----END CERTIFICATE-----
        -----BEGIN CERTIFICATE-----
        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
        -----END CERTIFICATE-----
    '';
in {
    options.dotfiles.wifi.enable = lib.mkOption {
        type = lib.types.bool;
        default = !config.boot.isContainer;
        description = "Declarative Wi-Fi from secrets/wifi.yaml. The host must be a recipient of that file in .sops.yaml.";
    };

    config = lib.mkIf cfg.enable {
        assertions = [
            {
                assertion = eduroamServerDomain != "";
                message = "modules/base/wifi.nix: set eduroamServerDomain so eduroam verifies the RADIUS server.";
            }
        ];

        sops.secrets = lib.genAttrs ["freakatronics_psk" "getawaybay_psk" "home_psk" "hotspot_psk" "lac_psk" "eduroam_identity" "eduroam_password"] (_: {
            sopsFile = ../../secrets/wifi.yaml;
        });

        sops.templates."wifi.env" = {
            content = ''
                FREAKATRONICS_PSK=${secret.freakatronics_psk}
                GETAWAYBAY_PSK=${secret.getawaybay_psk}
                HOME_PSK=${secret.home_psk}
                HOTSPOT_PSK=${secret.hotspot_psk}
                LAC_PSK=${secret.lac_psk}
            '';
            restartUnits = ["NetworkManager-ensure-profiles.service"];
        };

        networking.networkmanager.ensureProfiles = {
            environmentFiles = [config.sops.templates."wifi.env".path];
            profiles.Freakatronics = {
                connection = {
                    id = "Freakatronics";
                    type = "wifi";
                    autoconnect = "true";
                };
                wifi = {
                    ssid = "Freakatronics";
                    mode = "infrastructure";
                };
                wifi-security = {
                    key-mgmt = "wpa-psk";
                    psk = "$FREAKATRONICS_PSK";
                };
                ipv4.method = "auto";
                ipv6 = {
                    method = "auto";
                    addr-gen-mode = "stable-privacy";
                };
            };
            profiles.Getawaybay = {
                connection = {
                    id = "Getawaybay";
                    type = "wifi";
                };
                wifi = {
                    mode = "infrastructure";
                    ssid = "Getawaybay";
                };
                wifi-security = {
                    auth-alg = "open";
                    key-mgmt = "wpa-psk";
                    psk = "$GETAWAYBAY_PSK";
                };
                ipv4.method = "auto";
                ipv6 = {
                    method = "auto";
                    addr-gen-mode = "default";
                };
            };
            profiles.homesweethome = {
                connection = {
                    id = "homesweethome";
                    type = "wifi";
                    autoconnect = "true";
                };
                wifi = {
                    hidden = "true";
                    mode = "infrastructure";
                    ssid = "homesweethome";
                };
                wifi-security = {
                    key-mgmt = "wpa-psk";
                    psk = "$HOME_PSK";
                };
                ipv4.method = "auto";
                ipv6 = {
                    method = "auto";
                    addr-gen-mode = "default";
                };
            };
            profiles.ISwearItWorkedYesterday = {
                connection = {
                    id = "ISwearItWorkedYesterday";
                    type = "wifi";
                    autoconnect = "true";
                };
                wifi = {
                    ssid = "ISwearItWorkedYesterday";
                    mode = "infrastructure";
                };
                wifi-security = {
                    auth-alg = "open";
                    key-mgmt = "wpa-psk";
                    psk = "$HOTSPOT_PSK";
                };
                ipv4.method = "auto";
                ipv6 = {
                    method = "auto";
                    addr-gen-mode = "default";
                };
            };
            profiles.LacLaBottom = {
                connection = {
                    id = "LacLaBottom";
                    type = "wifi";
                    autoconnect = "true";
                };
                wifi = {
                    ssid = "LacLaBottom";
                    mode = "infrastructure";
                };
                wifi-security = {
                    key-mgmt = "wpa-psk";
                    psk = "$LAC_PSK";
                };
                ipv4.method = "auto";
                ipv6 = {
                    method = "auto";
                    addr-gen-mode = "default";
                };
            };
        };

        # eduroam is configured in iwd directly. The profile is rendered by sops-nix into
        # /run/secrets/rendered (root, 0400) and copied into iwd's state dir before iwd starts.
        sops.templates."eduroam.8021x" = {
            content = ''
                [Security]
                EAP-Method=PEAP
                EAP-Identity=${
                    if eduroamAnonymousIdentity == null
                    then secret.eduroam_identity
                    else eduroamAnonymousIdentity
                }
                EAP-PEAP-CACert=embed:eduroam_ca
                EAP-PEAP-ServerDomainMask=${eduroamServerDomain}
                EAP-PEAP-Phase2-Method=MSCHAPV2
                EAP-PEAP-Phase2-Identity=${secret.eduroam_identity}
                EAP-PEAP-Phase2-Password=${secret.eduroam_password}

                [Settings]
                AutoConnect=true

                [@pem@eduroam_ca]
                ${eduroamCa}
            '';
            restartUnits = ["iwd-eduroam-provision.service"];
        };

        systemd.services.iwd-eduroam-provision = {
            description = "Provision iwd eduroam profile from sops";
            wantedBy = ["iwd.service"];
            before = ["iwd.service"];
            serviceConfig = {
                Type = "oneshot";
                RemainAfterExit = true;
            };
            script = ''
                install -d -m 700 /var/lib/iwd
                install -m 600 ${config.sops.templates."eduroam.8021x".path} /var/lib/iwd/eduroam.8021x
            '';
        };
    };
}
