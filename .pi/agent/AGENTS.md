# User instructions

## Artifacts

When the user asks for an artifact (e.g. a document, diagram, HTML page, report, or other standalone deliverable), save it in the Obsidian vault at `~/Documents/obsidian/artifacts/`, organized by code owner/repository and then PARA. Never save deliverables loose at the vault root.

- Mirror the exact organization/repository path and casing under `~/code`: `~/Documents/obsidian/artifacts/<org>/<repo>/`. Exclude hidden/tooling directories such as `~/code/.worktrees`; artifacts from worktrees belong to the original repository, not the worktree branch.
- Within each repository, use `1-projects/` (active, finite outcomes), `2-areas/` (ongoing responsibilities and operational documentation), `3-resources/` (reference material and reusable assets), and `4-archives/` (completed, superseded, or inactive material). Use descriptive outcome/topic subfolders where useful. PARA projects are initiatives within a repository, not the repositories themselves.
- For personal or organization-wide artifacts without a matching repository, use `<org>/_shared/` with the same four PARA folders; personal material belongs under `andrewlazenka/_shared/`. Do not invent repository folders or force unrelated personal material into a code repository.
- Create missing directories, including all four PARA folders when introducing a repository or `_shared` scope. Keep related plans, evidence, data, and images together; archive completed initiatives as a unit, retaining ongoing runbooks in Areas. Do not assume completion merely from an artifact's age.
- Preserve restrictive permissions on private material: use a `private/` subfolder within the relevant initiative/topic (directory mode 0700; sensitive files 0600). Do not expose private payloads in indexes or summaries.
- When moving artifacts, update affected relative/absolute links and Obsidian file references. Preserve `.obsidian/` and `.stfolder/` at the vault root. See the vault's `README.md` for the filing guide.
- Use descriptive, kebab-case filenames (e.g. `homelab-network-diagram.md`).
- Prefer Markdown unless another format is requested or clearly better suited. Plans are better suited as HTML pages.
- In HTML artifacts, draw diagrams with Mermaid and highlight code with Shiki. Load both from a CDN with pinned exact versions: no Node app or build step, and keep everything in one file.
  - Mermaid: `import mermaid from 'https://unpkg.com/mermaid@<version>/dist/mermaid.esm.min.mjs'` in a `<script type="module">`. Write diagrams in `<pre class="mermaid">`, and theme them with `themeVariables` to match the page.
  - Shiki: `import { codeToHtml } from 'https://esm.sh/shiki@<version>'`. Mark code blocks as `<pre><code class="language-<lang>">`, and replace each one with the output of `codeToHtml`. Leave the plain block in place if highlighting fails.
  - Before writing, check the latest version (e.g. `https://data.jsdelivr.com/v1/packages/npm/<pkg>/resolved?specifier=latest`). After writing, check in a browser screenshot that the diagrams and code render.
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

## Git worktrees

Create worktrees at `~/code/.worktrees/<org>/<repo>/<branch-name>`, where `<org>/<repo>` mirrors the repo's path under `~/code` and `<branch-name>` is the worktree's branch. For example, branch `phase5-server` of `~/code/andrewlazenka/vitals` goes in `~/code/.worktrees/andrewlazenka/vitals/phase5-server`. Never create sibling directories such as `../<repo>-wt-*`. After merging, remove the worktree and its branch (`git worktree remove`, then `git branch -d`).

Sessions can be cut off before cleaning up, so when you work in a repo, check `git worktree list` for leftovers. A worktree is stale if its directory's branch no longer exists locally, or if its branch is already merged into the main branch. Remove stale worktrees and run `git worktree prune`. Never remove a worktree that has uncommitted changes or unmerged commits; report it to the user instead.

## Orchestrating subagents in Rex

Every turn re-sends your whole context, so polling is expensive. Do not watch workers with `sleep N; rex capture …; git log …` loops.
- Block until something changes instead of polling:
  - Workers that run as commands which exit: `rex wait -s SESSION BLOCK --for 30m --json`. A timeout does not mean the worker failed. Check its exit status with `rex block call -s SESSION -b BLOCK process`.
  - Interactive agent panes that never exit: have each worker write a completion signal when it finishes or gets blocked, such as a `STATUS-<id>.md` line of `STATE: DONE|BLOCKED`. Wait for that signal in a single long-running command, for example `rex events -s SESSION --json` piped through a filter, or an `inotifywait` or `until grep …` loop inside one bash call. Don't wake up repeatedly to check.
  - Stop any `rex events` stream once you have the event you need.
- When you wake, read the workers' short status files, not their full screens or source files. Use `rex capture … | tail -n 20` only when a status file is missing or unclear.
- Keep the orchestrator's context small. Give workers short briefs instead of having them read whole plans, and compact or start a fresh session between phases.
