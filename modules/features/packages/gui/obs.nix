{ ... }: {
    flake.nixosModules.packagesGUIOBS = { lib, pkgs, ... }: {
        options.local.packages.obs = lib.mkOption {
            type = lib.types.package;
            readOnly = true;
            description = "Resolved OBS Studio package for this host.";
        };

        config.local.packages.obs = pkgs.wrapOBS {
            plugins = [ pkgs.obs-studio-plugins.obs-backgroundremoval ];
        };
    };
}
