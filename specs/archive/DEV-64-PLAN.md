# DEV-64 Agent instructions for the public repository, swappable with a cwf profile

Deliver L5 from [MARKSHARC-PLAN.md](../MARKSHARC-PLAN.md) under
[MARKSHARC-SPEC.md](../MARKSHARC-SPEC.md) section 6.17, which this unit adds.

## Decisions

| Question | Decision | Why |
| --- | --- | --- |
| How does a profile switch stay out of `git status`? | The root links are tracked, and the command sets the skip-worktree bit on them while a rendered profile is active. | Tracked links that are only listed in `.gitignore` still show as type changes once `cwf` replaces them. With the bit set, `git status`, `git add -A` and `git add -u` see nothing, and every commit carries the links. Operator decision. |
| Where do the cwf settings live? | `ai/cwf-settings.yaml` is tracked. The root `.cwf-settings.yaml` is an ignored copy that the command writes and removes. | The generic state has no workflow-tool file at the root, `cwft` gets its own file name, and choosing a variant never edits a tracked file. Operator decision. |
| How is `phase-lite` or `phase` chosen? | A variant argument, `lite` by default. Lines in the settings source are tagged `# variant: NAME`. | No preset name is written into portable code. Operator decision. |
| One source for the guidance? | The five root slots in `ai/ext/slots/` fill both the generic guide and every rendered profile. | The issue asks for one source. `cwf` reads the slots through its repository extension. |
| Which repository does the command change? | The git work tree of the current directory, when it has `ai/AGENTS.md`. | The installed command belongs to the main checkout, but the work is done in a worktree. |
| Who removes a render? | The tool that made it: `<tool> ai remove --force`. | Design rule 8. The command reads the manifest only to check, before a switch, that it names a regular file found at a root link path. |
| What about the tool's block in `.gitignore`? | The command restores `.gitignore` to its bytes from before the switch. | The `full` preset adds `.cwf/phase-runs/` to the block and `lite` removes it, so no committed block suits both. The last block already ignores `.cwf*`. |

Findings from trials with `cwf` 0.22.0 in a scratch clone:

- `cwf ai install` refuses while `CLAUDE.md` exists and is not its own render, a symbolic link
  included. The links must be removed first.
- `cwf ai remove --force` removes the render and the manifest. It leaves `.cwf-settings.yaml`,
  `.cwf/` and its `.gitignore` block.
- A request for `cwf` to handle links gracefully is filed with the tool's maintainers as ENG-1662.
- `cwft` 0.2.0 rejects the settings source (`repo_version` is unknown to it). The command then
  returns to generic and exits 1, so the `cwft` profile works only once `cwft` catches up.
- Rendered roots warn above 16384 bytes. The slots are sized to stay below that in both variants;
  the largest root is 16013 bytes.

## Scope

1. **Guidance sources** (`ai/`)
   - `ai/ext/module.yaml` and `ai/ext/slots/root_{overview,authority_notes,rules,codebase,toolchain}.md`.
   - `ai/AGENTS.md.template`, and the generated `ai/AGENTS.md`.
   - `ai/cwf-settings.yaml`, moved from the root, with the `lite` and `full` variant lines.
   - Root `AGENTS.md` and `CLAUDE.md` as links to `ai/AGENTS.md`, added with `git add -f`.
2. **Ignore rules**: restore `.cwf*`, add `.marksharc-ai-profile`, re-include `ai/AGENTS.md`.
3. **`marksharc ai`** (`core/cli/ai`): `profile [generic|cwf|cwft] [variant]` and
   `render [--check]`, as section 6.17 specifies; usage text in `bin/marksharc`; completion
   entries in `core/completions/marksharc.comp`.
4. **Checks**
   - `tests/spec/zsh/ai_spec.sh`: every behaviour in 6.17, in a temporary repository with stub
     `cwf` and `cwft` commands.
   - `tests/spec/repo/hygiene_spec.sh`: the ignore rules, the tracked links, no other tracked
     agent configuration, and a current `ai/AGENTS.md`. The `Docs` workflow runs it too, because
     the main workflow skips Markdown-only changes.
5. **Documentation**: specification sections 1, 6.2 and 6.17; `docs/COMMANDS.md`;
   `docs/DEVELOPING.md`; `docs/DESIGN-RULES.md` where it names the old rule; `tests/README.md`;
   `CHANGELOG.md`; the L5 entry in `MARKSHARC-PLAN.md`.

Out of scope: testing against a real `cwft`, which has not caught up with `cwf`; and the
private overlay's `cwf-new` hook, which runs `cwf ai install --force` and must call
`marksharc ai profile cwf` instead once this merges.

## Verification

- `tests/check`.
- In a scratch clone with the real `cwf`: generic to `cwf`, `cwf` to `cwf full`, and back to
  generic, with `git status --porcelain`, `git add -A -n` and `git add -u -n` empty after each
  step, and `cwf ai status --check` clean while a profile is active.
- A checkout in the old hand-rendered state, after it receives this change, reaches a managed
  `cwf` profile.
- A fresh clone has both root links, and they resolve to `ai/AGENTS.md`.
