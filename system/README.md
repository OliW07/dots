# Machine-specific system configuration

Snapshots only: no privileged files have been installed or changed.
Install reviewed files as root-owned copies, never symlinks into this repository.

- logind.conf: disables normal lid handling; requires the custom lid watcher.
- tlp.conf: full source-device configuration, including battery power settings.
- udev/rules.d/99-usb-keyboard-mouse.rules: USB power exceptions for this hardware.
- sudoers.d/50-tlp: source rule allowing oliver to run two TLP profile commands.
  The installed rule could not be read, so equivalence is unverified.

Before installing, compare with the destination's existing configuration and
back it up. Adapt the username and hardware IDs where needed. Use root:root
ownership, mode 0644 for configuration, and 0440 for sudoers. Validate sudoers
with visudo before installation and validate the full configuration afterward.

Protected /etc/sudoers.d and /etc/polkit-1/rules.d could not be audited:
passwordless sudo is unavailable. Review those locally with sudo before
declaring the system migration complete. Do not blindly overwrite system files.

Oura/Bluetooth units are intentionally excluded.
