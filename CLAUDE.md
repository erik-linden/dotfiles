# Notes for Claude

Read NOTES.md first (constraints, decisions, open questions) and README.md.

* Configs should still tolerate missing programs: not every machine has
  everything installed.
* Target versions are what Ubuntu 24.04 apt ships, except for tools
  installed from the offline bundle or their own installers.
* Machines with and without internet are both supported. Don't hard-code
  "no internet" into configs; offline-only steps belong in docs/SETUP.md,
  marked as such.
* Programs not from apt are installed per user without sudo: where the
  program's own installer puts it if it has one, otherwise single files in
  `~/.local/bin` and folders in `~/.local/opt/<name>` + a link in
  `~/.local/bin` (see "Where hand-installed programs go" in docs/SETUP.md).
* Colors come from docs/palette.md. Terminal programs should use the
  terminal's colors (named ANSI colors) where they can, instead of hex values.
* Update docs/keybindings.md when bindings change; it only lists keys that
  can't be discovered in the programs themselves. Don't change the user's
  core bindings.
* The user also edits this by hand: prefer plain, commented configs over
  clever ones.
* NOTES.md only holds what still applies. When a decision changes, update or
  remove its entry; history and test results go in commit messages.
