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

