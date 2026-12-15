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
