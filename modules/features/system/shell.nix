{ ... }: {
    flake.nixosModules.systemShell = { lib, pkgs, ... }: {
        users.defaultUserShell = pkgs.bashInteractive;
        environment.shells = [ pkgs.bashInteractive ];
        environment.shellAliases = {
            l = null;
            ll = null;
            ls = null;
        };

        services.lorri.enable = true;

        programs.direnv = {
            enable = true;
            nix-direnv.enable = true;
        };

        programs.bash = {
            enable = true;

            loginShellInit = ''
                if [ -r ~/.config/bashrc ]; then
                  . ~/.config/bashrc
                fi
            '';

            # The user prompt sets PROMPT_COMMAND. Load it before direnv adds its hook.
            promptInit = "";
            interactiveShellInit = lib.mkBefore ''
                if [ -r ~/.config/bashrc ]; then
                  . ~/.config/bashrc
                fi
            '';
        };
    };
}
