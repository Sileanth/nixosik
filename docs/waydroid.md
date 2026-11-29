# Android apps with Waydroid

Waydroid is enabled on helios through `mc.waydroid.enable`. Use a Wayland
desktop session (Niri, Hyprland, or Plasma Wayland).

After rebuilding the NixOS configuration and rebooting, initialize Android:

```sh
sudo waydroid init
```

For Google Play, use `sudo waydroid init -s GAPPS` instead on the first
initialization. Google Play may require device certification; see the wiki below.

## NVIDIA on helios

Waydroid requires software rendering with the installed NVIDIA driver.
After initialization, stop the container:

```sh
sudo systemctl stop waydroid-container
sudoedit /var/lib/waydroid/waydroid.cfg
```

Add these entries under the existing `[properties]` section:

```ini
ro.hardware.gralloc=default
ro.hardware.egl=swiftshader
```

Apply the settings and start Android:

```sh
sudo waydroid upgrade -o
sudo systemctl start waydroid-container
waydroid session start
```

Once Android is ready, run in another terminal:

```sh
waydroid show-full-ui
```

Install an APK with `waydroid app install /path/to/app.apk`. ARM-only apps
require additional translation support; software rendering also limits gaming
performance.

Sources:

- https://wiki.nixos.org/wiki/Waydroid
- https://docs.waydro.id/faq/get-waydroid-to-work-through-a-vm
