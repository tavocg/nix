{ ... }: {
    flake.nixosModules.gamingSteam = { ... }: {
        programs = {
            gamescope = {
                enable = true;
                # FIXME: Retest capSysNice = true. Keep it enabled if Steam
                # games launch under Gamescope without Bubblewrap errors.
                capSysNice = false;
            };

            steam = {
                enable = true;
                # gamescopeSession.enable = true;
            };
        };
    };
}
