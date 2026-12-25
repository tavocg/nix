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

                # FIXME: Remove this override. Nixpkgs cdaea04 already disables
                # SVT-AV1 for ALVR's FFmpeg 6.0, which fails to build with SVT-AV1 4.x.
                package = pkgs.alvr.override {
                    ffmpeg-alvr = pkgs.alvr.ffmpeg-alvr.override {
                        ffmpeg_6 = pkgs.ffmpeg_6.override { withSvtav1 = false; };
                    };
                };
            };
        };
}
