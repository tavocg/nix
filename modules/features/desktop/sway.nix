{ inputs, ... }: {
    flake.nixosModules.desktopSway = { pkgs, ... }: {
        local.wayland.enable = true;

        programs.sway = {
            enable = true;
            wrapperFeatures.gtk = true;
            extraPackages = with pkgs; [
                wl-clipboard
                bemenu
                slurp
                grim
                wtype
                foot
                inputs.shtatus.packages.${pkgs.stdenv.hostPlatform.system}.default
            ];
        };
    };

    flake.nixosModules.desktopSwayAutologin = { config, lib, ... }: {
        config = lib.mkMerge [
            (lib.mkIf config.programs.sway.enable {
                programs.bash.loginShellInit = ''
                    if [[ "$(tty)" == /dev/tty1 ]]; then
                      exec ${lib.getExe config.programs.sway.package}
                    fi
                '';
            })
            (lib.mkIf config.local.user.enable {
                services.getty = {
                    autologinUser = config.local.user.name;
                    # FIXME: Retest autologinOnce = true. Sway should start on
                    # tty1 at boot and return to a login prompt after logout.
                    autologinOnce = false;
                };
            })
        ];
    };
}
