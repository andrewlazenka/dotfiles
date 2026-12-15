# User instructions

## Artifacts

When the user asks for an artifact (e.g. a document, diagram, HTML page, report, or other standalone deliverable), save it to `~/Documents/obsidian/artifacts/`.
- Assume the directory exists, create the directory if it does not exist.
- Use descriptive, kebab-case filenames (e.g. `homelab-network-diagram.md`).
- Prefer Markdown unless another format is requested or clearly better suited.
- Plans are better suited as HTML pages
- Tell the user the full path of the saved artifact.
- Record where the artifact came from so the session can be resumed later:
  - `host`: machine hostname where the artifact was created (e.g. output of `hostname -s`)
  - `directory`: absolute working directory of the session
  - `session`: the current agent session ID, from whatever harness you're running in (check its environment variables or session info). Write `unknown` if none is available.
- Markdown artifacts: put these fields in YAML frontmatter at the top of the file.
- HTML artifacts: show these fields near the top of the page (e.g. a small metadata block under the title).
- Other formats: put them at the top in whatever header or comment syntax the format supports.

## Cross-machine operations

Prefer Rex over SSH when orchestrating work on another machine (e.g. "copy this directory to homelab", "run this on homelab"). Rex servers are reachable over Tailscale, so you can drive a remote machine directly without SSH or fetching SSH keys from the 1Password CLI.

- Target a remote machine with `rex -S <host>` (e.g. `rex -S homelab ...`). Run `rex hosts` to see configured hosts and `rex hosts check` to see which are reachable.
- Start a session on the remote machine with `rex -S <host> new <task-label>`, then run commands in it with `rex -S <host> run -s <session> --wait -- <command>` and read output with `rex -S <host> capture -s <session> -b <block> --trim`.
- Use paths and programs that exist on the remote machine.
- For file transfers, prefer a mechanism that doesn't need SSH from here: commit and `git pull` on the destination via its Rex session, or place files in a Syncthing-shared folder (e.g. `~/Documents/obsidian/artifacts/`).
- Fall back to SSH only if Rex can't reach the host. Tell the user Rex was unavailable and why.
- Clean up Rex resources you created once the work is complete: close panes with `rex block close`, tabs with `rex window close`, and sessions with `rex kill` (add `-S <host>` for remote machines). Only remove resources you created. Never close your own session (`$REX_SESSION`) or anything the user opened. If the user should review output first, leave it open and tell them what to close afterward.
