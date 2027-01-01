#!/usr/bin/env python3
import argparse
from pathlib import Path
import shutil
import shlex
import subprocess
import sys

system = sys.platform
root = Path(__file__).resolve().parent
home = Path.home()

parser = argparse.ArgumentParser(description="Set up dotfiles on macOS or Fedora.")
parser.add_argument(
    "--apply", action="store_true", help="run setup instead of previewing it"
)
parser.add_argument(
    "--force", action="store_true", help="replace paths that conflict with symlinks"
)
parser.add_argument(
    "--deps-only", action="store_true", help="skip symlinks, services, and wallpaper"
)
args = parser.parse_args()

if system not in {"darwin", "linux"}:
    parser.error(f"unsupported platform: {system}")


def read_packages(path):
    packages = []
    for line in path.read_text().splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            packages.append(line)
    return packages


def package_commands(root, system):
    platform_dir = root / "platform"
    packages = read_packages(platform_dir / "packages.txt")
    packages += read_packages(platform_dir / system / "packages.txt")

    if system == "linux":
        commands = [
            ["sudo", "dnf", "-y", "copr", "enable", "sdegler/hyprland"],
            ["sudo", "dnf", "-y", "copr", "enable", "atim/starship"],
            ["sudo", "dnf", "-y", "copr", "enable", "komapro/nerd-fonts"],
            ["sudo", "dnf", "-y", "install", "--allowerasing", *packages],
        ]
    else:
        commands = [["brew", "install", "--adopt", *packages]]

    if system == "linux" and not (home / ".local/bin/zen").exists():
        commands.append(
            [
                "bash",
                "-c",
                "curl -fsSL https://github.com/zen-browser/updates-server/raw/refs/heads/main/install.sh | bash",
            ]
        )

    if not (home / ".opencode/bin/opencode").exists() and not shutil.which("opencode"):
        commands.append(
            ["bash", "-c", "curl -fsSL https://opencode.ai/v2/install | bash"]
        )

    return commands


def run(command, apply):
    print(shlex.join(command), flush=True)
    if apply:
        subprocess.run(command, check=True)


def get_linux_links(root):

    platform = root / "platform/linux"

    links = {
        "kitty.conf": ".config/kitty/kitty.conf",
        "mimeapps.list": ".config/mimeapps.list",
        "nvim.desktop": ".local/share/applications/nvim.desktop",
        "user-dirs.dirs": ".config/user-dirs.dirs",
        "hypr": ".config/hypr",
        "noctalia": ".config/noctalia",
        "xdg-desktop-portal.conf": ".config/xdg-desktop-portal/portals.conf",
    }
    for name in (
        "hyprlock-once",
        "hypr-suspend-lock",
        "lock-and-suspend",
        "lid-watcher",
        "screenshot",
        "brigh-notify",
        "vol-notify",
        "media-notify",
    ):
        links["hypr/support/bin/" + name] = ".local/bin/" + name

    links = {str(platform / key): val for key, val in links.items()}
    links[root / "wallpapers/brown-mountains.jpg"] = (
        ".config/wallpapers/brown-mountains.jpg"
    )

    for path in (platform / "noctalia/applications").glob("*.desktop"):
        links[str(path)] = ".local/share/applications/" + path.name
    for version in ("gtk-3.0", "gtk-4.0"):
        for path in (platform / "gtk" / version).glob("*"):
            if path.is_file():
                links[str(path)] = f".config/{version}/{path.name}"
    for path in (platform / "services").rglob("*"):
        if path.is_file() and path.suffix in (".service", ".timer", ".conf"):
            links[str(path)] = ".config/systemd/user/" + str(
                path.relative_to(platform / "services")
            )
    return links


def setup_linux_logind(apply):
    # systemd-logind runs with ProtectHome=yes, so it cannot read a symlink
    # pointing into /home. Install a copy instead of symlinking the source.
    source = root / "system/logind.conf"
    target = Path("/etc/systemd/logind.conf.d/10-dots-lid.conf")
    if (
        target.is_file()
        and not target.is_symlink()
        and target.read_bytes() == source.read_bytes()
    ):
        return
    if apply:
        run(
            ["sudo", "install", "-D", "-m", "0644", str(source), str(target)],
            apply=True,
        )
        run(["sudo", "systemctl", "reload", "systemd-logind.service"], apply=True)
    else:
        print(f"install {source} -> {target}")


def get_darwin_links(root):
    links = {
        ".bash_profile": ".bash_profile",
        "aerospace": ".config/aerospace",
        "bordersrc": ".config/borders/bordersrc",
        "ghostty/config.ghostty": ".config/ghostty/config.ghostty",
        "ghostty/themes/Warm Earth": ".config/ghostty/themes/Warm Earth",
    }
    links = {root / "platform/darwin" / key: value for key, value in links.items()}
    return links


def get_links(root):

    links = {
        ".bashrc": ".bashrc",
        "opencode": ".config/opencode",
        "starship.toml": ".config/starship.toml",
        "clang-format": ".clang-format",
        "gitconfig": ".gitconfig",
        "btop.conf": ".config/btop/btop.conf",
        "gh.yml": ".config/gh/config.yml",
        "nvim": ".config/nvim",
    }

    links = {root / key: value for key, value in links.items()}

    if system == "linux":
        return links | get_linux_links(root)

    return links | get_darwin_links(root)


def create_symlinks(apply=False):
    for source, destination in get_links(root).items():
        source = Path(source)
        if not source.exists():
            parser.error(f"missing source: {source}")
        target = home / destination
        if target.resolve() == root or root.is_relative_to(target.resolve()):
            parser.error(f"destination contains this repository: {target}")
        if target.is_symlink() and target.resolve() == source.resolve():
            continue
        path = target
        while not path.parent.is_dir():
            path = path.parent
        if path.exists() or path.is_symlink():
            if not args.force:
                parser.error(f"{path} already exists; use --force to replace it")
            if not apply:
                print(f"replace {path}")
            elif path.is_dir() and not path.is_symlink():
                shutil.rmtree(path)
            else:
                path.unlink()

        if apply:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.symlink_to(source, target_is_directory=source.is_dir())
        else:
            print(f"{target} -> {source}")


def setup_systemctl():
    run(["systemctl", "--user", "daemon-reload"], args.apply)
    run(
        [
            "systemctl",
            "--user",
            "enable",
            "hypridle.service",
            "lid-watcher.service",
            "noctalia.service",
        ],
        args.apply,
    )


def setup_darwin_wallpaper():
    wallpaper = root / "wallpapers/brown-mountains.jpg"
    script = """on run argv
    tell application "System Events" to set picture of every desktop to item 1 of argv
end run"""
    run(
        ["/usr/bin/osascript", "-e", script, "--", str(wallpaper)],
        args.apply,
    )


# Install dependancies
for command in package_commands(root, system):
    run(command, args.apply)

if not args.deps_only:
    # Check all links before changing any of them.
    create_symlinks()
    if system == "linux":
        setup_linux_logind(args.apply)
    if args.apply:
        create_symlinks(apply=True)
    if system == "darwin":
        setup_darwin_wallpaper()
    else:
        setup_systemctl()
