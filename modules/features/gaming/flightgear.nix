{ self, ... }: {
    flake.nixosModules.gamingFlightGear = { pkgs, ... }: {
        environment.systemPackages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.flightgear-vr
            pkgs.opentrack
        ];
    };

    perSystem =
        { lib, pkgs, ... }:
        let
            flightgear = pkgs.flightgear.overrideAttrs (old: {
                buildInputs = old.buildInputs ++ [ pkgs.openxr-loader ];
                cmakeFlags = old.cmakeFlags ++ [
                    (lib.cmakeBool "ENABLE_VR" true)
                    (lib.cmakeBool "SYSTEM_OSGXR" false)
                    # FlightGear otherwise silently disables VR if OpenXR is missing.
                    (lib.cmakeBool "CMAKE_REQUIRE_FIND_PACKAGE_OpenXR" true)
                ];
            });
            headtracker = pkgs.fetchsvn {
                url = "https://svn.code.sf.net/p/flightgear/fgaddon/trunk/Addons/Headtracker";
                rev = "22010";
                hash = "sha256-2JyhsJr92Fd7IK/KYIYYD/bM3t8Z6UWylFP59qnDroc=";
            };
            # SteamVR loads Vulkan and EGL dynamically when creating an OpenXR instance.
            xrLibs = lib.makeLibraryPath [
                pkgs.vulkan-loader
                pkgs.libglvnd
            ];
        in
        {
            packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
                flightgear-vr = pkgs.symlinkJoin {
                    pname = "flightgear-vr";
                    inherit (flightgear) version meta;
                    paths = [ flightgear ];
                    nativeBuildInputs = [ pkgs.makeWrapper ];
                    postBuild = ''
                        wrapProgram "$out/bin/fgfs" --prefix LD_LIBRARY_PATH : "${xrLibs}"
                        makeWrapper "$out/bin/fgfs" "$out/bin/fgfs-headtracker" \
                            --add-flags "--addon=${headtracker}" \
                            --add-flags "--generic=socket,in,120,localhost,5542,udp,opentrack"
                    '';
                };
            };
        };
}
