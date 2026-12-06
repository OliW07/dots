#!/usr/bin/env python3
import argparse
from pathlib import Path
import shutil
import shlex
import subprocess

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument(
    "--apply", action="store_true", help="install packages and create links (default: preview only)"
)
args = parser.parse_args()
root = Path(__file__).resolve().parent
home = Path.home()
packages = [
    line.strip() for line in (root / "packages.txt").read_text().splitlines()
    if line.strip() and not line.lstrip().startswith("#")
]

# Explicit mappings avoid installing archived alternatives under hypr/support.
links = {
    ".bashrc": ".bashrc",
    ".clang-format": ".clang-format",
    ".gitconfig": ".gitconfig",
    "kitty.conf": ".config/kitty/kitty.conf",
    "btop.conf": ".config/btop/btop.conf",
    "starship.toml": ".config/starship.toml",
    "mimeapps.list": ".config/mimeapps.list",
    "nvim.desktop": ".local/share/applications/nvim.desktop",
    "user-dirs.dirs": ".config/user-dirs.dirs",
    "gh/config.yml": ".config/gh/config.yml",
    "nvim": ".config/nvim",
    "hypr": ".config/hypr",
    "noctalia": ".config/noctalia",
    "xdg-desktop-portal": ".config/xdg-desktop-portal",
}
for path in sorted((root / "noctalia/applications").glob("*.desktop")):
    links[str(path.relative_to(root))] = ".local/share/applications/" + path.name
for path in sorted((root / ".bashrc.d").glob("*.sh")):
    links[str(path.relative_to(root))] = ".bashrc.d/" + path.name
for version in ("gtk-3.0", "gtk-4.0"):
    for path in sorted((root / "gtk" / version).glob("*")):
        if path.is_file():
            links[str(path.relative_to(root))] = f".config/{version}/{path.name}"
for path in sorted((root / "services").rglob("*")):
    if path.is_file() and path.suffix in (".service", ".timer", ".conf"):
        links[str(path.relative_to(root))] = ".config/systemd/user/" + str(
            path.relative_to(root / "services")
        )
for name in (
    "hyprlock-once",
    "hypr-suspend-lock",
    "lock-and-suspend",
    "lid-watcher",
    "power-mode",
    "screenshot",
    "brigh-notify",
    "vol-notify",
    "media-notify",
):
    links["hypr/support/bin/" + name] = ".local/bin/" + name

# Validate everything before changing any destinations.
for source, destination in links.items():
    if not (root / source).exists():
        parser.error(f"missing source: {source}")
    target = home / destination
    if target.resolve() == root or root.is_relative_to(target.resolve()):
        parser.error(f"destination contains this repository: {target}")

for action in (
    ["copr", "enable", "atim/starship"],
    ["copr", "enable", "komapro/nerd-fonts"],
    ["install", *packages],
):
    command = ["sudo", "dnf", "-y", *action]
    print(shlex.join(command), flush=True)
    if args.apply:
        subprocess.run(command, check=True)

for source, destination in links.items():
    source = root / source
    target = home / destination
    if target.is_symlink() and target.resolve() == source.resolve():
        continue
    print(f"{target} -> {source}")
    if not args.apply:
        continue
    if target.exists() or target.is_symlink():
        if target.is_dir() and not target.is_symlink():
            shutil.rmtree(target)
        else:
            target.unlink()
    target.parent.mkdir(parents=True, exist_ok=True)
    target.symlink_to(source, target_is_directory=source.is_dir())

for action in (["daemon-reload"], ["enable", "hypridle.service", "lid-watcher.service", "noctalia.service"]):
    command = ["systemctl", "--user", *action]
    print(shlex.join(command), flush=True)
    if args.apply:
        subprocess.run(command, check=True)
if not args.apply:
    print("Preview only. Run with --apply to install.")
print("System files, gh/hosts.yml and archived support configs are not installed.")
