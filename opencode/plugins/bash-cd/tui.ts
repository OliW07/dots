import { execFileSync } from "node:child_process";
import { homedir } from "node:os";
import { join } from "node:path";
import { Plugin } from "@opencode/plugin/tui";

function resolveDirectory(cwd: string, target: string) {
  if (target === "~") target = homedir();
  else if (target.startsWith("~/")) target = join(homedir(), target.slice(2));

  return execFileSync(
    "/opt/homebrew/bin/bash",
    [
      "-c",
      'source "$HOME/.config/dots/.bashrc.d/zoxide.sh" && cd "$@" >/dev/null && printf %s "$PWD"',
      "bash-cd",
      ...(target ? [target] : []),
    ],
    { cwd, encoding: "utf8", stdio: "pipe" },
  );
}

export default Plugin.define({
  id: "bash-cd",
  setup(context) {
    context.keymap.layer(() => ({
      mode: "global",
      priority: 10,
      commands: [
        {
          id: "bash-cd.change-directory",
          title: "Change working directory",
          slash: { name: "cd", arguments: true },
          run(input) {
            const route = context.ui.router.current();
            const session =
              route.type === "session"
                ? context.data.session.get(route.sessionID)
                : undefined;
            const cwd =
              session?.location.directory ??
              context.location?.directory ??
              context.data.location.default().directory;
            try {
              const directory = resolveDirectory(cwd, input?.trim() ?? "");
              context.keymap.dispatch("session.cd", directory);
            } catch (error) {
              context.ui.toast.show({
                variant: "error",
                message: error.stderr?.trim() || error.message,
              });
            }
          },
        },
      ],
    }));
  },
});
