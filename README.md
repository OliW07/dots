Welcome to my personal, highly overcomplicated configuration system for my dot files.

I like to keep all my app configurations and custom scripts / workflows in one place, so switching between new devices is a smooth experience. So here you are!

## Setup

```sh
python3 setup.py                       # preview setup
python3 setup.py --deps-only --apply   # install dependencies only
python3 setup.py --apply               # install packages and configure the desktop
python3 setup.py --force               # overwrite conflicts with symlinks
