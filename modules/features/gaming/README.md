# ALVR and FlightGear on desktop

## ALVR on desktop

Run `sudo make switch` on `desktop`. Open ALVR from the application menu or run
`alvr_dashboard` whenever you want to use the headset.

1. Install SteamVR in Steam. On the GTX 1060 desktop under Hyprland, set its
   launch options to `env -u WAYLAND_DISPLAY alvr-steamvr %command%`.
   This runs [ALVR's recommended vrmonitor.sh](https://github.com/alvr-org/ALVR/wiki/Linux-Troubleshooting)
   with NixOS Qt 5.15 to avoid the [SteamVR Qt crash](https://github.com/ValveSoftware/SteamVR-for-Linux/issues/1062).
   Run SteamVR once and close it.
2. Finish the ALVR setup wizard. NixOS already opens TCP and UDP ports 9943
   and 9944.
3. Click **Launch SteamVR** in ALVR. Open the matching ALVR client on the
   headset on the same network and select **Trust** for it under **Devices**.

### SteamVR error 303 on the GTX 1060

<!-- FIXME: Remove the depot and launcher workaround once stock SteamVR
streams to PhoneVR through ALVR on the GTX 1060 without error 303. -->

SteamVR 2.18.4 and 2.19.7 crashed in the compositor on this desktop. PhoneVR
streaming worked with ALVR 20.14.1 and SteamVR 2.15.6 using the 2.18.4
`bin/linux64/vrcompositor-launcher.sh`. The newer script finds
`LegacySteamRuntime/legacy-steam-runtime`. The older one loops on
`legacy-run-stub.sh` with this Steam client.

Steam updates or file verification can replace this local workaround.
If the same crash returns, download the [two depots](https://github.com/alvr-org/ALVR/issues/3296)
from the Steam console.

```text
download_depot 250820 250823 6872847796886137069
download_depot 250820 250824 8448055372836238157
```

With SteamVR closed, keep a backup of the current installation. Merge both
depots into a fresh directory, retain `tools/steamvr_environments` and
`drivers/htc` from the backup, and copy the 2.18.4 launcher script into
`bin/linux64/`. Put this directory in place of `steamapps/common/SteamVR`.
Launch through ALVR so it can rename the downloaded compositor to
`vrcompositor.real` and create its wrapper symlink. Check that SteamVR
starts before connecting PhoneVR.

## FlightGear with OpenXR

The `desktop` configuration installs one FlightGear build for both modes.
For a normal flight, open FlightGear from the application menu or run
`fgfs --launcher --disable-vr`. ALVR and SteamVR can stay closed.

For [VR](https://wiki.flightgear.org/Virtual_reality), select SteamVR as the
OpenXR runtime in SteamVR settings. Connect the headset through ALVR, then run
`fgfs --launcher --enable-vr`. Choose the flight on the monitor and click
**Fly!**. You can also toggle VR under **View → VR Options**.

If the Steam library covers the cockpit, right-click the SteamVR status
window on the monitor and select **Toggle Dashboard**. Without VR controllers,
you can also use **Developer → Debug Commands** and run
`system_dashboard_toggle` once.

The `fgfs` wrapper makes the Vulkan loader and GL/EGL libraries available to
SteamVR's OpenXR runtime. If `xrCreateInstance` returns `-2`, check
`~/.local/share/Steam/logs/xrclient_.txt` for the underlying error.

## FlightGear with OpenTrack

1. Open `opentrack`, choose your input device, and select **FlightGear** as
   the output. Set the destination to `127.0.0.1` on UDP port `5542`, then
   click **Start**.
2. Run `fgfs-headtracker --launcher --disable-vr` and start a flight.
3. Use **Headtracker → Headtracker Options** to adjust tracking in the cockpit.

The `fgfs-headtracker` command loads the [Headtracker add-on](https://sourceforge.net/p/flightgear/fgaddon/HEAD/tree/trunk/Addons/Headtracker/)
and configures the local UDP input. The regular `fgfs` command and the
FlightGear application menu entry keep their existing behavior.
