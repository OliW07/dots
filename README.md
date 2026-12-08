Welcome to my personal, highly overcomplicated configuration system for my dot files.

I like to keep all my app configurations and custom scripts / workflows in one place, so switching between new devices is a smooth experience. So here you are!

## Setup

```sh
python3 setup.py                       # preview setup
python3 setup.py --deps-only --apply   # install dependencies only
python3 setup.py --apply               # install packages and configure the desktop
```

`platform/packages.txt` lists packages with the same install name in Homebrew and DNF. Use
`platform/darwin/packages.txt` or `platform/linux/packages.txt` for OS-specific names and tools.
Homebrew resolves both formula and cask names from the macOS list.

macOS setup uses Homebrew. Fedora setup uses DNF and needs
repositories that provide Hyprland and Noctalia, such as the `sdegler/hyprland` COPR for Hyprland.

Full setup creates symlinks on both platforms after package installation succeeds. On Fedora it
also enables user services. On macOS it sets the wallpaper on every connected display.

## Branches

Use `mac-work` for ClickHouse SQL support. Mirror any other commits made there to
`main`, and regularly merge `main` into `mac-work`.
