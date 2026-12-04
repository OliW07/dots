Welcome to my personal, highly overcomplicated configuration system for my dot files.

I like to keep all my app configurations and custom scripts / workflows in one place, so switching between new devices is a smooth experience. So here you are!

## Install user symlinks

```sh
python3 setup.py          # preview DNF installation and symlinks
python3 setup.py --apply  # install packages, then replace destinations without backups
```

Applying deletes existing destination files/directories without backups. Preview first.

Fedora dependencies are listed in `packages.txt`. DNF must already have repositories
providing Hyprland and Noctalia configured (this device uses the
`sdegler/hyprland` COPR).
Package installation must succeed before any links are replaced.
