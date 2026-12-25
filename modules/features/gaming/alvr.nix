{ ... }: {
    flake.nixosModules.gamingALVR =
        { lib, pkgs, ... }:
        let
            # FIXME: Drop the Qt wrapper and update the README launch options
            # once SteamVR's vrmonitor starts with its bundled Qt on Hyprland.
            inherit (pkgs.qt5) qtbase qtmultimedia qtsvg;
            qtLibs = lib.makeLibraryPath [
                qtbase
                qtmultimedia
                qtsvg
            ];
            # SteamVR 2.19.7's Qt 5.5 crashes when vrmonitor loads OpenSSL 3.
            # Run vrenv first so it won't put its bundled Qt ahead of ours.
            steamVR = pkgs.writeShellScriptBin "alvr-steamvr" ''
                if [[ -z "''${STEAMVR_VRENV:-}" ]]; then
                    exec "$PWD/bin/vrenv.sh" "$0" "$@"
                fi
                export LD_LIBRARY_PATH="${qtLibs}:$LD_LIBRARY_PATH"
                export QT_PLUGIN_PATH="${lib.getBin qtbase}/${qtbase.qtPluginPrefix}"
                export QT_QPA_PLATFORM=xcb
                exec "$STEAMVR_TOOLSDIR/bin/vrmonitor.sh" "$@"
            '';
        in
        {
            # Launching vrmonitor.sh directly uses Steam's FHS environment.
            programs.steam.extraPackages = [
                steamVR
                # SteamVR's bundled Qt xcb plugin
                pkgs.libsm
                pkgs.libice
                # vrserver and vrcompositor
                pkgs.sdl2-compat
                # SteamVR's browser process (vrwebhelper)
                pkgs.nss
                pkgs.nspr
            ];

            programs.alvr = {
                enable = true;
                openFirewall = true;

                # FIXME: Drop this package block once the stock build succeeds.
                # nix build .#nixosConfigurations.desktop.pkgs.alvr --no-link
                # This revision predates the Rust and Clang breakage and the SVT-AV1 fix.
                package =
                    let
                        pinned = builtins.getFlake "github:nixos/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6";
                        prev = pinned.legacyPackages.${pkgs.stdenv.hostPlatform.system};
                    in
                    prev.alvr.override {
                        ffmpeg-alvr = prev.alvr.ffmpeg-alvr.override {
                            ffmpeg_6 = prev.ffmpeg_6.override { withSvtav1 = false; };
                        };
                    };
            };
        };
}
