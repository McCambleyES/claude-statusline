# Claude Code status line

A two-line status line for [Claude Code](https://code.claude.com/docs/en/statusline) that shows how full your context and usage limits are at a glance.

![Three example status lines: low, medium and high usage](example.svg)

**Line 1:** the session name, model, effort level, and how much of the context window is used, as a percentage and in tokens.

**Line 2:** bars for your 5-hour and 7-day usage limits, then the current directory and git branch, such as `my-app · feature/checkout-redesign`.

The bars and their colour change with use: green below 50%, yellow below 80%, red from 80%. Anything Claude Code doesn't send is left out, so a fresh session shows less until the first reply.

## Install

You need `bash`, `git`, `awk` and `jq` at `/usr/bin/jq` (it ships with macOS 15 and later; elsewhere, install `jq` and change the path in the script).

```sh
curl -o ~/.claude/statusline.sh https://raw.githubusercontent.com/McCambleyES/claude-statusline/main/statusline.sh
chmod +x ~/.claude/statusline.sh
```

Then add this to `~/.claude/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "~/.claude/statusline.sh"
}
```

The status line appears the next time Claude Code redraws it.

### Shorter directory names

By default the directory is shown with `~` for your home folder, such as `~/code/my-app`. If you keep your projects in one folder, set `STATUSLINE_ROOT` to it in the same file, and directories inside it are shown relative to it: `~/code/my-app/src` becomes `my-app/src`.

```json
"env": {
  "STATUSLINE_ROOT": "~/code"
}
```

## Notes

- Each run saves the input Claude Code sent to `~/.claude/statusline-last.json`, so you can check which fields are available. Delete the `printf` line near the top of the script if you don't want that file.
- The usage bars appear only on plans that report usage limits to the status line.
- Colours come from your terminal's own palette (standard ANSI cyan, magenta, green, yellow and red), so they follow your theme. The image above uses a One Dark palette.
