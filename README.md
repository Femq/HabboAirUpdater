# HabboAirPlus Updater

**Windows only.** This updater replaces the Habbo Launcher SWF used by the Habbo AIR client, so you still run Habbo normally through the Habbo Launcher / Play button.

## Quick start

1. Create a folder anywhere you want for the updater.
2. Put `HabboAir_Updater.bat` in that folder.
3. Run `HabboAir_Updater.bat`.
4. On first run, choose the default Habbo folder or enter a custom install path.
5. Use the menu to update the client when a newer SWF is available.

A small Windows batch updater for automatically downloading and replacing `HabboAir.swf` in an installed Habbo AIR client.

It is designed around the Habbo install path used by the official launcher, can auto-detect the latest `air\<number>` folder, stores its settings in a local config file, and provides a simple console-style menu for updates and maintenance.

## Main menu

![Main Menu](images/main-menu.png)

## What it does

- Detects the default Habbo AIR install directory under `%APPDATA%\Habbo Launcher\downloads\air\<highest number>`.
- Lets the user switch between detected default and a custom install path.
- Checks the latest upstream SWF commit and only downloads when a newer version is available.
- Stores updater settings in `habboair_config.txt` and auto-upgrades older config files when new keys are added.
- Creates a `.bak` backup before replacing the current SWF.
- Includes a hidden debug flow for restoring the backup when needed.

## Upstream project

This updater is intended for use with **HabboAirPlus**, the custom Habbo AIR client project by LilithRainbows.

- Repository: [LilithRainbows/HabboAirPlus](https://github.com/LilithRainbows/HabboAirPlus)
- Releases: [HabboAirPlus Releases](https://github.com/LilithRainbows/HabboAirPlus/releases)
- SWF file: [HabboAir.swf](https://github.com/LilithRainbows/HabboAirPlus/blob/main/HabboAir.swf)

The upstream repository describes HabboAirPlus as an enhanced version of the Habbo AIR Client, and its releases page exposes downloadable builds while the repository contains the tracked `HabboAir.swf` file used by this updater.

## Notes about upstream status

The upstream `README.txt` currently warns that the project is temporarily suspended or outdated until further notice, and recommends the official Habbo client for the latest updates.

The upstream repository still exposes the project, release history, and `HabboAir.swf` file path, which is why this updater can still target that source URL and commit history.

## Files

Typical project structure:

```text
HabboAirPlus-Updater/
├─ HabboAir_Updater.bat
├─ README.md
└─ images/
   └─ main-menu.png
```

At runtime, the updater will also create:

```text
habboair_config.txt
HabboAir.swf
HabboAir.swf.bak
```

## Config

The updater creates `habboair_config.txt` automatically the first time it runs.

Example:

```ini
TARGET_DIR=
LAST_COMMIT_SHA=
DOWNLOAD_URL=https://raw.githubusercontent.com/LilithRainbows/HabboAirPlus/main/HabboAir.swf
SPOOF_USER_IN_CONSOLE=0
BACKUP_AVAILABLE=0
BACKUP_PATH=
BACKUP_LAST_COMMIT_SHA=
```

### Important behavior

- If `DOWNLOAD_URL` is missing, blank, or malformed, the updater resets it back to the default raw GitHub URL.
- `SPOOF_USER_IN_CONSOLE` is a hidden option intended for manual config editing only.
- Older config files are upgraded automatically when new keys are introduced.

## Usage

1. Create a folder anywhere you want for the updater.
2. Place `HabboAir_Updater.bat` in that folder.
3. Run `HabboAir_Updater.bat`.
4. On first run, let it detect the Habbo install folder or choose a custom path.
5. Use the menu to update the client when a newer SWF is available.

> This tool updates the SWF used by the launcher-based client. It does not replace the launcher itself.

## Backup and restore

Before replacing an existing `HabboAir.swf`, the updater creates `HabboAir.swf.bak` in the same target directory.

A hidden debug flow can restore that backup and reset the saved commit state so a fresh update can be installed again afterward.

## Disclaimer

This project is an unofficial helper script for automating SWF replacement in a local Habbo AIR installation. Review the upstream project, its current status, and any related risks before using it.
