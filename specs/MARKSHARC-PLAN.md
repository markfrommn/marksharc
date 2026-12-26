# MarkSharc Program Plan

> **For agentic workers:** this is the programme-level plan. Each entry below is one pull request and one Linear issue. Before starting an entry, write its task-level plan in `specs/` (superpowers:writing-plans), then execute it with superpowers:subagent-driven-development or superpowers:executing-plans. Move the plan to `specs/archive/` when the issue is Done.

**Goal:** Replace the shell support in `mark-desktop-files` with `marksharc`, a public, modular framework for zsh and fish with bash environment parity, without a day of broken shells on any host.

**Architecture:** A read-only framework repo, a user-owned overlay in `~/.config/marksharc`, and per-host cache and state. Functional areas are modules. Env is declared once and rendered per shell; interactive behaviour is native; complex commands are zsh executables with a small directive protocol.

**Tech stack:** zsh 5.9+, fish 4.x, Bash 4.4+ interactive and Bash 3.2 environment parity (delivered in [DEV-50](https://linear.app/psols/issue/DEV-50), [DEV-61](https://linear.app/psols/issue/DEV-61), [DEV-80](https://linear.app/psols/issue/DEV-80)–[DEV-83](https://linear.app/psols/issue/DEV-83)); ShellSpec 0.28.1; GitHub Actions on macOS and Ubuntu; atuin, starship, fzf, zoxide; git for distribution and sync.

**Spec:** [MARKSHARC-SPEC.md](MARKSHARC-SPEC.md). The plan argues from the spec; read both. Since [DEV-47](https://linear.app/psols/issue/DEV-47) that file is the current-state contract; where this plan cites spec sections 2, 3, 4.1–4.4, 5, 9, 11 or 12, it means the original design in [archive/MARKSHARC-SPEC-2026-11-design.md](archive/MARKSHARC-SPEC-2026-11-design.md). The launch commands (P3.9) have their own [LAUNCH-SPEC.md](LAUNCH-SPEC.md) and [LAUNCH-PLAN.md](LAUNCH-PLAN.md).
Interactive Bash (L2) has its own approved [BASH-SPEC.md](BASH-SPEC.md); [DEV-61](https://linear.app/psols/issue/DEV-61) is the
design/docs PR, and [DEV-80](https://linear.app/psols/issue/DEV-80)–[DEV-83](https://linear.app/psols/issue/DEV-83) delivered the runtime.
Declarative completions (L8) have their own approved [COMPLETION-SPEC.md](COMPLETION-SPEC.md)
and [COMPLETION-PLAN.md](COMPLETION-PLAN.md); [DEV-84](https://linear.app/psols/issue/DEV-84) is the design/docs PR, and [DEV-85](https://linear.app/psols/issue/DEV-85)–[DEV-87](https://linear.app/psols/issue/DEV-87)
delivered the renderer, command specs, and Carapace wiring.

**Tracking:** Linear project [MarkSharc](https://linear.app/psols/project/marksharc-3ff9057f0630/issues), team Public. Planning issue [DEV-33](https://linear.app/psols/issue/DEV-33) (Done). Milestones track the phases below; status synced against Linear on 2026-12-24.

## Global constraints

- macOS and Linux are both supported in every PR. Native Windows is not a target.
- Day-to-day shell use requires only the native shell. `marksharc` CLI commands require zsh.
- Shell startup is quiet, offline, and makes no installs. Batch and agent sessions print nothing.
- A missing optional tool or directory never breaks startup.
- Portable code contains no personal values (user, host, org, or site names; home paths). They come from the overlay.
- The framework checkout is never written to at run time. State goes to `~/.cache/marksharc` and `~/.local/state/marksharc`.
- No rendered agent configuration is committed to `marksharc` (`.claude/`, `.agents/`, `.omp/`, `.cwf*` and rendered root files stay ignored). The root `AGENTS.md` and `CLAUDE.md` are tracked only as links to the generic guide `ai/AGENTS.md` (spec 6.17). The workflow tool is `cwf`; `cwft` is supported by the same command but untested.
- Every behaviour change ships with a spec. Tests use a temporary HOME and command stubs, never real services.
- Config files use the line-directive format from spec section 6.5. No TOML or YAML parser is required on a host.
- Each PR leaves the author's hosts working. Changes land on the Mac first, then sol.

## Phases

| Phase                    | Repo                                                                  | Status                                                         | Outcome                                                                                                                            | Issues                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| ------------------------ | --------------------------------------------------------------------- | -------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Pre-migration         | mark-desktop-files                                                    | **Done** (7/7)                                                 | zsh runs in the target module layout, without Oh-My-Zsh, in place                                                                  | [DEV-34](https://linear.app/psols/issue/DEV-34), [DEV-35](https://linear.app/psols/issue/DEV-35), [DEV-36](https://linear.app/psols/issue/DEV-36), [DEV-37](https://linear.app/psols/issue/DEV-37), [DEV-38](https://linear.app/psols/issue/DEV-38), [DEV-39](https://linear.app/psols/issue/DEV-39), [DEV-40](https://linear.app/psols/issue/DEV-40)                                                                                                                                                                                                                                                                                                                                                                                                         |
| 2. MVP                   | marksharc                                                             | **Done** (8/8 core; P2.7 moved to Cleanup)                     | Every regular host runs zsh from `marksharc`; 90% test inventory complete                                                          | [DEV-41](https://linear.app/psols/issue/DEV-41), [DEV-42](https://linear.app/psols/issue/DEV-42), [DEV-43](https://linear.app/psols/issue/DEV-43), [DEV-44](https://linear.app/psols/issue/DEV-44), [DEV-71](https://linear.app/psols/issue/DEV-71), [DEV-45](https://linear.app/psols/issue/DEV-45), [DEV-46](https://linear.app/psols/issue/DEV-46), [DEV-48](https://linear.app/psols/issue/DEV-48) ([DEV-47](https://linear.app/psols/issue/DEV-47) tracked in Cleanup)                                                                                                                                                                                                                                                                                   |
| 3. Modernization         | marksharc (+ overlay [DEV-69](https://linear.app/psols/issue/DEV-69)) | **Done** (15/15)                                               | Rendered env, bash env, write-once commands, Day 0/Day 2, mux adapters, interactive upgrades, Carapace, push sync, launch commands | [DEV-49](https://linear.app/psols/issue/DEV-49), [DEV-50](https://linear.app/psols/issue/DEV-50), [DEV-68](https://linear.app/psols/issue/DEV-68), [DEV-69](https://linear.app/psols/issue/DEV-69), [DEV-51](https://linear.app/psols/issue/DEV-51), [DEV-52](https://linear.app/psols/issue/DEV-52), [DEV-53](https://linear.app/psols/issue/DEV-53), [DEV-54](https://linear.app/psols/issue/DEV-54), [DEV-55](https://linear.app/psols/issue/DEV-55), [DEV-56](https://linear.app/psols/issue/DEV-56), [DEV-78](https://linear.app/psols/issue/DEV-78), [DEV-79](https://linear.app/psols/issue/DEV-79), [DEV-74](https://linear.app/psols/issue/DEV-74), [DEV-75](https://linear.app/psols/issue/DEV-75), [DEV-76](https://linear.app/psols/issue/DEV-76) |
| 4.1 Fish                 | marksharc                                                             | **Done** (2/2)                                                 | Fish on the same structure                                                                                                         | [DEV-57](https://linear.app/psols/issue/DEV-57), [DEV-58](https://linear.app/psols/issue/DEV-58)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              |
| 4.2 Interactive Bash     | marksharc                                                             | **Done** (5/5)                                                 | Full interactive Bash 4.4+ parity and Bash 3.2 env compatibility                                                                   | [DEV-61](https://linear.app/psols/issue/DEV-61) (L2 design), [DEV-80](https://linear.app/psols/issue/DEV-80), [DEV-81](https://linear.app/psols/issue/DEV-81), [DEV-82](https://linear.app/psols/issue/DEV-82), [DEV-83](https://linear.app/psols/issue/DEV-83) (L2.1–L2.4)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| 5. Advanced/Forward | marksharc | **Done** (8 Done, 1 Deferred) | Opt-in mise, coexist install, declarative completions (L8), legacy history import (L9) | Done: [DEV-62](https://linear.app/psols/issue/DEV-62) (L3), [DEV-72](https://linear.app/psols/issue/DEV-72) (L6), [DEV-63](https://linear.app/psols/issue/DEV-63) (L4), [DEV-84](https://linear.app/psols/issue/DEV-84) (L8 design), [DEV-85](https://linear.app/psols/issue/DEV-85), [DEV-86](https://linear.app/psols/issue/DEV-86), [DEV-87](https://linear.app/psols/issue/DEV-87) (L8.1–L8.3), [DEV-65](https://linear.app/psols/issue/DEV-65) (L9); Deferred: [DEV-60](https://linear.app/psols/issue/DEV-60) (L1) |
| 6. Cleanup/Wrapup & Bugs | marksharc / mark-desktop-files | **In Progress** (6 Done, 7 Backlog) | Housekeeping, docs, agent guide and doctor/pager fixes complete; two small `git-worktree` fixes, a Carapace completion fix, overlay shell parity, UX retro, `mark-desktop-files` shell removal and spec closeout remain | Done: [DEV-77](https://linear.app/psols/issue/DEV-77) (P3.12), [DEV-70](https://linear.app/psols/issue/DEV-70) (W3), [DEV-67](https://linear.app/psols/issue/DEV-67) (W1), [DEV-66](https://linear.app/psols/issue/DEV-66) (W2), [DEV-47](https://linear.app/psols/issue/DEV-47) (P2.7), [DEV-64](https://linear.app/psols/issue/DEV-64) (L5); Backlog: [DEV-89](https://linear.app/psols/issue/DEV-89), [DEV-90](https://linear.app/psols/issue/DEV-90), [DEV-91](https://linear.app/psols/issue/DEV-91), [DEV-95](https://linear.app/psols/issue/DEV-95), [DEV-73](https://linear.app/psols/issue/DEV-73) (WX), [DEV-59](https://linear.app/psols/issue/DEV-59) (WY), [DEV-88](https://linear.app/psols/issue/DEV-88) (WZ) |

Total tracked in the Linear project: 60 issues ([DEV-33](https://linear.app/psols/issue/DEV-33)–[DEV-91](https://linear.app/psols/issue/DEV-91) and [DEV-95](https://linear.app/psols/issue/DEV-95)): **52 Done**, **7 Backlog** ([DEV-59](https://linear.app/psols/issue/DEV-59), [DEV-73](https://linear.app/psols/issue/DEV-73), [DEV-88](https://linear.app/psols/issue/DEV-88), [DEV-89](https://linear.app/psols/issue/DEV-89), [DEV-90](https://linear.app/psols/issue/DEV-90), [DEV-91](https://linear.app/psols/issue/DEV-91), [DEV-95](https://linear.app/psols/issue/DEV-95)), and **1 Deferred** ([DEV-60](https://linear.app/psols/issue/DEV-60)). Nothing is in progress.

Two framework changes came from outside the project, from issues PSOLS-45 and PSOLS-46 (both Done): [PR #46](https://github.com/markfrommn/marksharc/pull/46) makes `bootstrap` skip a missing Homebrew on Linux and adds the `homebrew` installer and `install --help`/`--list`; [PR #47](https://github.com/markfrommn/marksharc/pull/47) adds the `doctor` directive for module and overlay checks.

## Forward plan (remaining items)

Suggested order for the open work (excluding Deferred [DEV-60](https://linear.app/psols/issue/DEV-60)). The first four are small and independent of each other; WZ goes last because it retires this plan.

| Sequence | Entry | Issue | Repo | Status | Focus |
| --- | --- | --- | --- | --- | --- |
| 1 | — | [DEV-95](https://linear.app/psols/issue/DEV-95) | marksharc | Backlog | Stop `launch-repo --base-only` offering worktrees under Carapace where `/bin/sh` is dash, and run that example in CI; its local failure stops `tests/check` early |
| 2 | — | [DEV-90](https://linear.app/psols/issue/DEV-90) | marksharc | Backlog | Return the helper's failure status from the zsh `git-managed` and `git-unmanaged` functions, as Bash and fish do |
| 3 | — | [DEV-89](https://linear.app/psols/issue/DEV-89) | marksharc | Backlog | Decide `gwt-clean`'s undocumented `FORCE` override (remove it, or document and test it) and correct its two swapped messages |
| 4 | — | [DEV-91](https://linear.app/psols/issue/DEV-91) | mark-desktop-files | Backlog | Add fish and Bash halves for the overlay's `convoy`, `site-bac` and envman code, or record them as zsh-only |
| 5 | WX | [DEV-73](https://linear.app/psols/issue/DEV-73) | marksharc | Backlog | 1–2 week daily-use UX retrospective, including the Carapace evaluation and the real-tool checks carried from P2.7 |
| 6 | WY | [DEV-59](https://linear.app/psols/issue/DEV-59) | mark-desktop-files | Backlog | Remove retired shell startup code, leaving the overlay and the non-shell files |
| 7 | WZ | [DEV-88](https://linear.app/psols/issue/DEV-88) | marksharc | Backlog | Spec closeout: retire this plan and `MARKSHARC-SPEC.md` to `specs/archive/` behind generic `PLAN.md` and `SPEC.md` files |

## Dependencies

```mermaid
flowchart LR
  P1_1["P1.1 DEV-34"]
  P1_2["P1.2 DEV-35"]
  P1_3["P1.3 DEV-36"]
  P1_4["P1.4 DEV-37"]
  P1_5["P1.5 DEV-38"]
  P1_6["P1.6 DEV-39"]
  P1_7["P1.7 DEV-40"]
  P2_1["P2.1 DEV-41"]
  P2_2["P2.2 DEV-42"]
  P2_3["P2.3 DEV-43"]
  P2_4["P2.4 DEV-44"]
  P2_5["P2.5 DEV-45"]
  P2_6["P2.6 DEV-46"]
  P2_7["P2.7 DEV-47"]
  P2_8["P2.8 DEV-48"]
  P3_1["P3.1 DEV-49"]
  P3_2["P3.2 DEV-50"]
  P3_3["P3.3 DEV-51"]
  P3_4["P3.4 DEV-52"]
  P3_5["P3.5 DEV-53"]
  P3_6["P3.6 DEV-54"]
  P3_7["P3.7 DEV-55"]
  P3_8["P3.8 DEV-56"]
  P3_9_0["P3.9.0 DEV-78"]
  P3_9_1["P3.9.1 DEV-79"]
  P3_9_2["P3.9.2 DEV-74"]
  P3_9_3["P3.9.3 DEV-75"]
  P3_9_4["P3.9.4 DEV-76"]
  P4_1["P4.1 DEV-57"]
  P4_2["P4.2 DEV-58"]
  WX["WX DEV-73"]
  WY["WY DEV-59"]
  WZ["WZ DEV-88"]
  L1["L1 DEV-60"]
  L2["L2 design DEV-61"]
  L2_1["L2.1 DEV-80"]
  L2_2["L2.2 DEV-81"]
  L2_3["L2.3 DEV-82"]
  L2_4["L2.4 DEV-83"]
  L3["L3 DEV-62"]
  L4["L4 DEV-63"]
  L5["L5 DEV-64"]
  L6["L6 DEV-72"]
  L8["L8 design DEV-84"]
  L8_1["L8.1 DEV-85"]
  L8_2["L8.2 DEV-86"]
  L8_3["L8.3 DEV-87"]
  L9["L9 DEV-65"]
  P1_1 --> P1_2
  P1_2 --> P1_3
  P1_2 --> P1_4
  P1_4 --> P1_5
  P1_4 --> P1_6
  P1_5 --> P1_7
  P1_6 --> P1_7
  P1_5 --> P2_2
  P1_7 --> P2_2
  P2_1 --> P2_2
  P1_6 --> P2_3
  P2_2 --> P2_3
  P2_2 --> P2_4
  P2_4 --> P2_5
  P1_7 --> P2_6
  P2_3 --> P2_6
  P2_5 --> P2_6
  P2_4 --> P2_7
  P2_3 --> P2_8
  P2_6 --> P3_1
  P3_1 --> P3_2
  P3_1 --> P3_3
  P3_1 --> P3_4
  P2_6 --> P3_5
  P2_6 --> P3_6
  P3_6 --> P3_7
  P2_5 --> P3_8
  P3_3 --> P3_9_0
  P3_5 --> P3_9_0
  P3_8 --> P3_9_0
  P3_9_0 --> P3_9_1
  P3_9_1 --> P3_9_2
  P3_9_2 --> P3_9_3
  P3_9_3 --> P3_9_4
  P3_1 --> P4_1
  P4_1 --> P4_2
  P3_3 --> P4_2
  P2_6 --> WY
  P3_2 --> WY
  P4_2 --> WY
  P3_1 --> L1
  P3_2 --> L2
  L2 --> L2_1
  P3_3 --> L2_1
  L2_1 --> L2_2
  L6 --> L2_2
  L2_1 --> L2_3
  P3_9_4 --> L2_3
  L2_1 --> L2_4
  L2_2 --> L2_4
  L2_3 --> L2_4
  P3_7 --> L2_4
  P2_6 --> L3
  P2_4 --> L4
  P2_7 --> L5
  L3 --> L6
  P2_4 --> L8
  L8 --> L8_1
  L8_1 --> L8_2
  L8_2 --> L8_3
  P2_2 --> L9
  P2_4 --> WX
  P2_4 --> WZ
```

**Critical path to MVP:** P1.1 → P1.2 → P1.4 → P1.5 and P1.6 → P1.7 → P2.2 → P2.3 → P2.5 → P2.6.

**Parallel work:**

- P2.1 (repo scaffold and CI) has no dependency on Phase 1 and can start at once.
- P1.3 (history) runs beside P1.4 once P1.2 has merged.
- P1.5 and P1.6 split the interactive file by area and can run side by side. They both delete from `zsh.zshrc.interactive`, so merge one, rebase the other.
- P2.4 and P2.7 run beside P2.3. P2.8 follows P2.3.
- After cutover (P2.6): P3.1, P3.5, and P3.6 are independent of each other. P3.2, P3.3, P3.4, and P4.1 all wait on P3.1.
- P3.9.0 to P3.9.4 run in order after P3.3, P3.5, and P3.8.

## Gates

| Gate        | Check before moving on                                                                           |
| ----------- | ------------------------------------------------------------------------------------------------ |
| After P1.2  | A week of normal use on the Mac without Oh-My-Zsh, then sol. This is the highest behaviour risk. |
| After P1.7  | The portable tree passes the personal-value lint. Nothing public moves before this.              |
| Before P2.6 | CI is green on macOS and Ubuntu; `marksharc doctor` is clean on the Mac from a dev checkout.     |
| After P2.6  | One week on the Mac and sol from the new repo without a rollback. Then Modernization starts.     |
| After P3.1  | PATH and env are byte-identical before and after rendering on both hosts.                        |
| Before WY   | Every host that is still in use has been cut over.                                               |

## Host rollout order

1. The Mac (MarkMBM5): every change lands here first.
2. sol: the Linux reference host.
3. The other regular hosts, by `marksharc sync` once P2.5 exists.
4. Occasional hosts, when next visited; P3.8 removes the need to visit.

Rollback at any point before WY: `marksharc uninstall` restores the previous stubs, and `mark-desktop-files/config/zsh` is still present.

## Pull requests

### Phase 1: Pre-migration

#### P1.1 — Prune dead and abandoned zsh code ([DEV-34](https://linear.app/psols/issue/DEV-34)) — Done

- **Repo:** mark-desktop-files
- **Estimate:** 2
- **Depends on:** [DEV-33](https://linear.app/psols/issue/DEV-33)

**Goal:** Remove everything on the planned-abandonment list that does not depend on Oh-My-Zsh, so later PRs restructure less code.

**Scope**

- Delete legacy OS branches from `zsh.common` and `build_path`: Solaris, SunOS, FreeBSD, Ascend, iserver; X and OpenWindows dirs; quirk dirs; legacy MANPATH dirs.
- Delete Google and Manifest logic: `gcert`, `unlock_gnubby`, `g4d`, the history forwarder, `etc/zsh.gcp-mcp`, `etc/zsh.manifest-cloud`.
- Delete CVS and Perforce helpers and env, rbenv init, the xemacs fallback, and the `mroe` and `us` aliases.
- Delete `zsh.zshrc.reference.dont` and its `ZSH_SKIP_REFERENCE` branch, `mdf-switch`, `setup-terminal`, and the install-hint text blocks.
- Make `.bashrc` silent (remove the echo).
- Trace the `_encode: command not found` leak seen in agent shells and the `GOROOT` vs Homebrew `go` mismatch. Fix here if the cause is in pruned code; otherwise record the cause on P1.4 or P1.5.

**Tests**

- Existing ShellSpec suite stays green.
- New specs assert the removed names are undefined after startup.
- `environment_spec` updated for the trimmed path matrix.

**Done when**

- `tests/shell/run-tests --shell zsh spec/zsh` passes.
- Interactive startup on the Mac and sol shows no new errors.
- A before/after capture of `print -l $path` differs only by removed legacy directories.

#### P1.2 — Remove Oh-My-Zsh ([DEV-35](https://linear.app/psols/issue/DEV-35)) — Done

- **Repo:** mark-desktop-files
- **Estimate:** 5
- **Depends on:** P1.1 ([DEV-34](https://linear.app/psols/issue/DEV-34))

**Goal:** Run zsh with no Oh-My-Zsh, keeping the four behaviours chosen in the interview and starship as the only prompt.

**Scope**

- Delete `zsh.zshrc.ohmyzsh`, `etc/oh-my-zsh/`, `etc/links/*.zsh-theme`, p10k sourcing, `etc/zsh_plugins.txt`, the COMPFIX exports, and the OMZ-conditional kubectl and gcloud branches.
- Add the built-in pinned plugin loader. It clones only on an explicit command and never at startup. Load fzf-tab through it.
- Run native `compinit` with its dump in the cache dir. Keep the live zstyles; drop the dead ones.
- Add native replacements: Alt-arrow directory navigation widgets, coloured man pages, and a command-not-found handler for Homebrew and apt.
- Remove prompt leftovers (`OPS1`, `VCPS1`, vcs_info block).
- Stop writing `.zcompdump*` into `config/zsh`.

**Tests**

- Startup spec with no `~/.oh-my-zsh` present.
- Plugin loader specs: a missing clone is skipped silently; the pinned commit is checked out; the `git` stub is never called during startup.
- Specs for widget and handler existence and for the compdump location.

**Done when**

- A fresh interactive shell works with `~/.oh-my-zsh` moved aside.
- Tab completion with fzf-tab, Alt-arrows, man colours, and command-not-found are checked by hand on the Mac, then sol.
- Startup time before and after is recorded in the PR.

**Notes:** Highest behaviour risk in the programme. Keybinding and completion feel cannot be tested from history. Rollback is a single revert.

#### P1.3 — Atuin-only history and legacy import ([DEV-36](https://linear.app/psols/issue/DEV-36)) — Done

- **Repo:** mark-desktop-files
- **Estimate:** 3
- **Depends on:** P1.2 ([DEV-35](https://linear.app/psols/issue/DEV-35))

**Goal:** Make atuin the only history store and bring the old history files into it.

**Scope**

- Remove the history option block and the `HIST*` and `DIRHIST*` exports. Unset `HISTFILE`; keep in-memory history for `!!` and recall.
- Define `history` and `h` over `atuin history list` with pipe-friendly output. Fall back to the builtin when atuin is absent.
- Add a small native-history fallback (one file under the state dir) for hosts without atuin.
- Write an import script with a dry-run mode: `~/.zsh_history`, `~/.zhistory`, `$ZDOTDIR/.zsh_history`, and the per-directory trees. Spike first on preserving each entry's directory; fall back to importing without it.
- Run the import on the Mac (including the `*-sol` copies) and on sol.
- Remove the history lines from `.gitignore` once nothing writes history into the repo.

**Tests**

- History wrapper specs with an atuin stub.
- Import script specs on fixture files: extended-history format, multi-line entries, a per-directory tree, duplicates.
- A spec that no history file is written under a temporary HOME.

**Done when**

- `history | egrep <pattern>` works.
- `atuin stats` reflects the imported entries.
- No history file grows in the repo or in HOME after a session.

**Outcome:** Delivered in [PR #11](https://github.com/markfrommn/mark-desktop-files/pull/11) (merged). The spike chose the histdb route: a temporary zsh-histdb database imported with `atuin import zsh-hist-db` keeps each entry's directory, timestamp, duration and host label, with plain `atuin import zsh` (no directories) when `sqlite3` is missing. The Mac and sol imports are an operator step after the dry run; pick one route and stay on it, because switching routes can duplicate rows.

#### P1.4 — Zsh core loader and session classes ([DEV-37](https://linear.app/psols/issue/DEV-37)) — Done

- **Repo:** mark-desktop-files
- **Estimate:** 5
- **Depends on:** P1.2 ([DEV-35](https://linear.app/psols/issue/DEV-35))

**Goal:** Replace the sentinel-driven startup chain with the target core: env and init phases, session classes, a module loader, and quiet startup.

**Scope**

- Create `config/zsh/core/` mirroring the target `core/zsh` (`zshenv.zsh`, `zprofile.zsh`, `zshrc.zsh`, `lib/`). `~/.zshenv` becomes a stub that sources it. `ZDOTDIR` is a generated directory under the state dir.
- Classify the session as `interactive`, `agent`, or `batch` in `MARKSHARC_SESSION`, replacing `interactive_shell`.
- Split the env phase from the init phase. Export the `MARKSHARC_ENV` marker. Re-assert PATH in `.zprofile`.
- Compute host facts with builtins; keep the old names as compatibility variables.
- Add the module loader: module list and options from `config.conf`; metadata from `module.conf` (`describe`, `requires`, `order`, `option`); load `env.zsh` and `init.zsh`; set up function autoload and completion paths.
- Add `_ms_init_cached`. Make startup silent. Add the verbose trace; `cs` and `li` become verbose reloads. Remove the PID sentinels and `zdo_*` flags.
- Rename `_mdf_*` to `_ms_*`. Keep `MDF_BASE` as a compatibility export.
- Wrap the not-yet-split interactive file in one transitional `legacy` module so the shell keeps working until P1.5 and P1.6 land.
- Check by hand how Claude Code and Codex load rc files with `ZDOTDIR` redirected; record the result in the PR.

**Tests**

- Contract specs: `zsh -c` and `zsh -ic` under agent markers produce no output; a PTY session gets the init phase.
- Specs for double-source idempotency, load order, `requires` skips, the mtime-keyed cache, and reload.

**Done when**

- The Mac runs on the new loader for two days.
- Agent sessions show no stray output.
- Startup time is no worse than after P1.2.

**Notes:** Can proceed in parallel with P1.3.

#### P1.5 — Restructure zsh into modules: environment and tools ([DEV-38](https://linear.app/psols/issue/DEV-38)) — Done

- **Repo:** mark-desktop-files
- **Estimate:** 5
- **Depends on:** P1.4 ([DEV-37](https://linear.app/psols/issue/DEV-37))

**Goal:** Split the environment and tool half of the interactive file and `build_path` into modules.

**Scope**

- Modules: `path`, `brew`, `zsh-options`, `editor`, `pager`, `ls`, `ps`, `nav`, `zoxide`, `completion`, `completion-fzf-tab`, `command-not-found`, `history-atuin`, `history-native`, `prompt-starship`, `node-nvm`, `go-gvm`, `python`, `bun`, `pnpm`, `rust`, `go`, `lmstudio`, `cuda`, `direnv`, `greeting`.
- Replace `build_path` with the tiered builder. The default tier order must reproduce today's PATH.
- Fix the ps helpers: keep the header without grep false matches; one implementation for macOS and Linux. Tidy the `ls` family.
- Make `GOROOT` consistent with the selected Go in `go-gvm`.
- Give each module its `module.conf` metadata.

**Tests**

- Per-module specs.
- PATH golden tests from directory-layout fixtures for macOS and Linux.
- ps helper specs against stubbed `ps` output.
- The existing nvm and gvm hook specs, moved.

**Done when**

- The `legacy` module holds no environment or tool code.
- PATH on the Mac and sol matches the pre-change capture except for documented removals.

**Notes:** Can proceed in parallel with P1.6.

**Notes for the implementer (from [DEV-37](https://linear.app/psols/issue/DEV-37)):**

- The loader checks `requires command` once, before any module's `env.zsh` changes PATH. A module that needs a Homebrew-installed tool can be skipped in a minimal-PATH shell unless `brew` loads first or the check moves after the env phase.
- In the `legacy` module, `build_path` activates gvm and detects Go only when `MARKSHARC_SESSION` is `interactive`, and never passes `--default`. Agent and batch shells get gvm's Go by PATH only: the default environment's `gvm_go_name`, read with builtins, or the newest `~/.gvm/gos/go*`, with no sourcing and no forks. Keep that split in `go-gvm`.
- Fortune is opt-in through `set legacy.greeting on`; carry that option to the `greeting` module.

**Outcome:** Delivered in [PR #13](https://github.com/markfrommn/mark-desktop-files/pull/13) (merged); task plan `docs/superpowers/plans/2026-11-20-dev-38-zsh-env-tool-modules.md` in `mark-desktop-files`. Operator decision: version-manager paths (gvm, nvm, pyenv shims) go in a new `manager` tier ahead of `brew` in every session class, a deviation from the old 6.7 order now written into the spec. One builtin Go selector serves every session class (gvm's default environment, else the newest Go), and `GOROOT` follows the first `go` on PATH. Intended PATH changes on the Mac: nvm's default node first in batch, agent and login shells; `~/.bun/bin` and `~/Library/pnpm` in the `user` tier; interactive shells on the default Go instead of the next-newest. `requires command` is checked at each module's turn against the live PATH plus pending tier directories.

**Notes for the implementer (from [DEV-38](https://linear.app/psols/issue/DEV-38)):**

- The `legacy` module (order 99) and the trimmed `zsh.zshrc.interactive` hold only system, workflow and personal code. P1.6 deletes both.
- The `dot_in_path` option is `path.dot_in_path`, default on, to reproduce today's PATH. P1.7 renames it to `core.dot_in_path` with the default off and the overlay setting it on.
- Fortune is now `set greeting.fortune on`; the old `legacy.greeting` key is gone.
- Personal PATH entries still added from the transitional `mark-tools` module (`~/etc/<user>-desktop-files` bin and scripts, sandcat, gam, envman) and `/opt/dell` in the `local` list move or go in P1.7.
- Check by hand on sol: the Linux tier order and Linuxbrew placement (option `brew.linuxbrew_tier`), the CUDA `/dev/nvidiactl` probe, the ps flags under procps, and nvm alias resolution.

#### P1.6 — Restructure zsh into modules: system and workflow ([DEV-39](https://linear.app/psols/issue/DEV-39)) — Done

- **Repo:** mark-desktop-files
- **Estimate:** 5
- **Depends on:** P1.4 ([DEV-37](https://linear.app/psols/issue/DEV-37))

**Goal:** Split the system helpers and workflow integrations into modules and delete the old startup files.

**Scope**

- Modules: `agent`, `ssh-agent`, `x11`, `docker`, `mux`, `titles`, `herdr`, `wezterm`, `cc-providers`, `git-worktree`, `cwf`, `fish-bridge`.
- Move cached agent state from `~/tmp/private` to the state dir, migrating the existing file.
- Parameterise: `repo-sync` takes `roots` and `orgs` options; `cwf-new` gets a post-create hook point; `gwt-clean` gets a pre-remove hook point.
- Remove the one-second sleep from `x11`.
- Keep `install-krew`, `install-gvm`, and `install-wezterm-terminfo` as functions in their modules until `marksharc install` exists.
- Delete the `legacy` module and `zsh.zshrc`, `zsh.login`, `zsh.common`, `zsh.functions`, `zsh.zshrc.interactive`.

**Tests**

- Move the existing specs (agents, cleanup, cwf, sync, titles, wrappers) beside their modules.
- New specs for the hook points and the state-file migration.

**Done when**

- `config/zsh` contains only `core/`, `modules/`, and stubs.
- All specs pass.
- `cwf-new`, `gwt-clean`, `claudek`, and `collie-default` are checked by hand on the Mac.

**Outcome:** Delivered in [PR #14](https://github.com/markfrommn/mark-desktop-files/pull/14) (merged); task plan `docs/superpowers/plans/2026-11-20-dev-39-system-workflow-modules.md` in `mark-desktop-files`. The twelve modules plus `cloud` (`install-krew`) hold the system and workflow code. Three transitional modules, `convoy`, `mdf` and `mark-tools`, hold the personal code that P1.7 moves. The `legacy` module and every old `zsh.*` file are gone, so `config/zsh` holds `core/`, `modules/`, and the `.zshenv.linux` and `.zshenv.mac` stubs. The ssh-agent cache is `$XDG_STATE_HOME/marksharc/ssh-agent/agent.<host>.sh`; the old `~/tmp/private` file moves there once, and a symlinked, foreign or group/world-writable source is refused. `cwf-new` runs `cwf_new_post_create_hooks` and `gwt-clean` runs `gwt_clean_pre_remove_hooks`; a failing or undefined hook stops the command and keeps the session or worktree. Operator decision: the 6.4 band 90–99 is last-running init (`titles` 90, `x11` 91, `ssh-agent` 93), with 95 and above kept for line-editor plugins, so `greeting` moved from 98 to 94. The hand checks on the Mac are an operator step after merge.

#### P1.7 — Carve out the private overlay ([DEV-40](https://linear.app/psols/issue/DEV-40)) — Done

- **Repo:** mark-desktop-files
- **Estimate:** 3
- **Depends on:** P1.5 ([DEV-38](https://linear.app/psols/issue/DEV-38)), P1.6 ([DEV-39](https://linear.app/psols/issue/DEV-39))

**Goal:** Separate personal content from portable code, so the portable tree can go public.

**Scope**

- Create `marksharc/` at the repo root: `config.conf`, `hosts/<host>.conf` for current hosts, `modules/convoy`, `modules/site-bac`, `modules/mark-tools`, `providers/`, `packages/`, `local/post.zsh`.
- Have the loader read `$MARKSHARC_CONFIG` (`~/.config/marksharc`, a link) and the private module directory.
- Move personal values out of the portable modules: work roots, the org list, the `core-platform` hook, BAC and Plesk code, gam, sandcat, envman, provider files.
- Set `core.dot_in_path on` in the overlay.
- Delete `etc/zsh.zshrc.user`.

**Tests**

- A lint spec that fails when the portable tree contains personal values (user name, home paths, org names, site names).
- Overlay specs: host file override, private module directory, option setting.
- The `core-platform` hook spec, moved from the cwf spec.

**Done when**

- The portable tree passes the personal-value lint.
- The overlay link exists on the Mac and sol.
- Behaviour is unchanged.

**Repository outcome ([DEV-40](https://linear.app/psols/issue/DEV-40)):** Delivered in [PR #16](https://github.com/markfrommn/mark-desktop-files/pull/16) (merged). The private overlay and portable-tree lint are implemented. Hermetic zsh tests exercise the loader, private modules and startup; they do not certify behavior on an installed host. Installing the links on the Mac and sol was an operator step after merge. Linux runtime and real CWF/provider integrations remain unverified by this change. See `docs/marksharc-overlay.md` in `mark-desktop-files`.

**Notes for the implementer (from [DEV-37](https://linear.app/psols/issue/DEV-37)):**

- Module selection today: with no `config.conf`, every module present loads. If `config.conf` has any `module <name>` line, only the listed modules load. If it has only `set` or `module <name> off` lines, everything loads except the `off` modules. Confirm or change this when the overlay arrives.
- The loader reads one module root, `config/zsh/modules`. `_ms_module_roots` must gain the overlay's `modules/` directory.
- The Plesk `dname=plesk-phorn` mapping lives in `modules/mark-tools/env.zsh`; it moves to the overlay's `site-bac` module.

**Notes for the implementer (from [DEV-39](https://linear.app/psols/issue/DEV-39)):**

- The personal code waits in three transitional modules. `convoy` (41) sets `git-worktree.roots` and `git-worktree.orgs`, finds `COMMON_DEV_TOOLS`, and registers the `core-platform` `cwf-new` hook first. `mdf` (40) exports `MDF_BASE`/`MDF_REL`, points `cc-providers.dir` at `$MDF_BASE/ai/providers`, and creates the `~/tmp/private/sockets` ssh ControlPath directories once per shell. `mark-tools` (60) holds sandcat, gam, envman, the Plesk mapping, the desktop-files bin directories, and the `etc/zsh.zshrc.user` source.
- `mark-tools` sits at 60 so its bin directories land after every other `user`-tier contributor (`go`, `rust`, `bun`, `pnpm`); `system_modules_spec` asserts that env order. Keep the overlay module after them.
- `etc/zsh.zshrc.user` now runs before the `titles` `cd .` kick, `x11` and `ssh-agent`; it used to run after the kick and x11.
- `modules_spec`'s personal-value check exempts the three transitional modules; the P1.7 lint replaces it.

### Phase 2: MVP

#### P2.1 — Repo scaffold, conventions, and CI ([DEV-41](https://linear.app/psols/issue/DEV-41)) — Done

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** [DEV-33](https://linear.app/psols/issue/DEV-33)

**Goal:** Make the new repo ready to receive code, with CI on both platforms from the first PR.

**Scope**

- Create the layout from spec section 6.2, with `memories/`, `specs/`, and `docs/`.
- Add a README skeleton and CHANGELOG; review `.gitignore` against the agent-config rule.
- Create a local, untracked `.cwf-settings.yaml` and render it by hand; document the steps in `docs/DEVELOPING.md`.
- Copy the test harness (runner wrapper, pinned ShellSpec, support files).
- Add a GitHub Actions workflow on `macos-latest` and `ubuntu-latest`: install zsh, fish, and ShellSpec at a pinned commit; lint with `zsh -n` and shellcheck (sh and bash files); run the suite.
- Copy the spec and plan into `specs/`.

**Tests**

- A smoke spec and the lint job pass on both runners.

**Done when**

- The PR merges with green CI on macOS and Ubuntu.
- The `cwf` workflow is usable in the repo.

**Notes:** No dependency on Phase 1; can start immediately.

#### P2.2 — Move the core and the environment and tool modules ([DEV-42](https://linear.app/psols/issue/DEV-42)) — Done

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** P1.5 ([DEV-38](https://linear.app/psols/issue/DEV-38)), P1.7 ([DEV-40](https://linear.app/psols/issue/DEV-40)), P2.1 ([DEV-41](https://linear.app/psols/issue/DEV-41))

**Goal:** Bring the core loader and the first module batch into the new repo, tested on both platforms.

**Scope**

- Copy `config/zsh/core` to `core/zsh` and the P1.5 modules to `modules/`, with their specs. Record the source commit in the commit message.
- Add the cross-shell contract suite to CI.
- Fix what the first Linux CI run exposes.
- `mark-desktop-files` keeps running from its own copy until cutover.

**Tests**

- All moved specs and the contract suite pass on macOS and Ubuntu.

**Done when**

- A shell started with `MARKSHARC_HOME=/data/work/mark/marksharc` loads the environment and tool modules on the Mac.

**Outcome:** Delivered in [PR #2](https://github.com/markfrommn/marksharc/pull/2) (merged). Source revision `dcdb605a36bdf821b39eddd5f0bd2095bc7ec81d`. The zsh core loader lives at `core/zsh` and the 26 P1.5 environment and tool modules at `modules/`, with the moved zsh suites, the cross-shell contract suite wired into CI, the repo hygiene suite and the personal-value lint over the portable tree. Final independent local gate counts: lint 50 files; zsh 198/198; contract 4/4; repo 26/26. The first Ubuntu run exposed competing global and insecure-directory `compinit` prompts plus a non-hermetic no-Go fixture; the fix makes the completion module the sole audited, non-interactive owner and the fixture independent of `/usr/bin`. Hosted run [44899859687](https://github.com/markfrommn/marksharc/actions/runs/44899859687) passed every check on macOS and Ubuntu at `5aaf370`; CI continues to verify each exact PR head. A shell started with the literal installed path `MARKSHARC_HOME=/data/work/mark/marksharc` remains an operator check after merge; the pre-merge runtime checks used this worktree with an isolated HOME. Follow-up [DEV-65](https://linear.app/psols/issue/DEV-65) records the legacy history import executable and its specs, deliberately not moved with this unit.

#### P2.3 — Move the system and workflow modules ([DEV-43](https://linear.app/psols/issue/DEV-43)) — Done

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** P1.6 ([DEV-39](https://linear.app/psols/issue/DEV-39)), P2.2 ([DEV-42](https://linear.app/psols/issue/DEV-42))

**Goal:** Bring the second module batch into the new repo.

**Scope**

- Copy the P1.6 modules and their specs.
- Confirm the personal-value lint passes in the public repo.
- Fix Linux-only failures.

**Tests**

- All moved specs pass on macOS and Ubuntu.

**Done when**

- A shell started from the new repo with the overlay behaves the same as the in-place version on the Mac.

**Outcome:** Delivered in [PR #3](https://github.com/markfrommn/marksharc/pull/3) (merged); task plan [2026-11-21-dev-43-move-system-workflow-modules.md](../docs/superpowers/plans/2026-11-21-dev-43-move-system-workflow-modules.md). Source revision `4f8469cf1544347e342289cf7d9f5bf1c29fa7e0` (origin/main). The 13 system and workflow modules (agent, ssh-agent, x11, docker, mux, titles, herdr, wezterm, cc-providers, git-worktree, cwf, fish-bridge, cloud) live at `modules/` with their module-local specs linked from `tests/spec/zsh/modules/`; `system_modules_spec` moved with the author's private-overlay assertions reproduced against a synthesized overlay with neutral values. The P1.6 coverage [DEV-42](https://linear.app/psols/issue/DEV-42) trimmed from the shared specs is restored the same way. Two source-state defects were exposed by the moved specs and resolved with failing evidence first: `cwf_spec` now pins the PR #18 codegraph reindex gate (init only when the session carries `.codegraph/.gitignore`; new `no-index` example), and `cleanup_spec` resolves a merge conflict committed upstream in PR #17 to the side that matches `gwt-clean`'s current invocations and the spec's `no-env` mode. `provider_cli_spec` did not move: it tests the source's `bin/model-test-provider.sh`, which has no destination in this layout (same treatment as [DEV-42](https://linear.app/psols/issue/DEV-42)'s `history_import_spec`). Final local gate counts on Linux: lint 57 files; zsh 304 examples, 0 failures, 1 platform skip; contract 4/4; repo 26/26; personal-value lint green over the enlarged portable tree. The final Mac in-place comparison is **unverified**: it cannot run from the Linux worktree and remains a manual acceptance step after merge. Hosted macOS and Ubuntu CI pass on PR #3.

#### P2.4 — Installer, stubs, and CLI base ([DEV-44](https://linear.app/psols/issue/DEV-44)) — Done

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** P2.2 ([DEV-42](https://linear.app/psols/issue/DEV-42))

**Goal:** Provide the Day 0 path and the `marksharc` command.

**Scope**

- Write `install.sh` in POSIX sh with `--home`, `--overlay`, and `--dry-run`. It backs up existing dotfiles with a manifest, writes the zsh stubs, and is safe to re-run.
- Write `bin/marksharc` with `reload`, `module list|enable|disable`, `uninstall`, and `version`.
- Add `templates/overlay/`.
- Add the safe fallback: if the core fails to load, set a minimal PATH and print one error line.

**Tests**

- Installer specs in a temporary HOME: fresh install, existing dotfiles, idempotent re-run, uninstall restores.
- CLI specs.
- A spec for the load-failure fallback.
- shellcheck on `install.sh`.

**Done when**

- A clean macOS account or Linux container reaches a working shell with the template overlay from the README command.

**Outcome:** Delivered in [PR #4](https://github.com/markfrommn/marksharc/pull/4) (merged); task plan [2026-11-21-dev-44-installer-stubs-cli-base.md](../docs/superpowers/plans/2026-11-21-dev-44-installer-stubs-cli-base.md).

- **Installer and stub:** `install.sh` (POSIX sh) uses `--home`, else its own checkout, else clones into `${XDG_DATA_HOME:-~/.local/share}/marksharc` (`MARKSHARC_REPO` overrides the source). It moves all five HOME zsh dotfiles into a manifest-backed backup and writes a single `~/.zshenv` stub, which falls back to a minimal PATH and one stderr line when the core fails to load. It never runs `chsh`.
- **CLI:** `marksharc` provides `version`, `module list|enable|disable` and `uninstall [--purge]`; `reload` is an interactive-shell function, so module file-scope declarations now use `-g` (spec 6.4). These installer choices were made by the operator in the phase session.
- **Gates:** local gates on macOS: lint 66 files; zsh 331, contract 4, install 40, repo 26 examples, 0 failures.
- **Day 0 verification:** `tests/e2e/install-e2e.sh` passes in a `debian:stable-slim` container for both the `--home` and the piped clone installs, and CI runs it on macOS and Ubuntu. The literal README `curl … | sh` command was verified in a clean container by P2.7 ([PR #44](https://github.com/markfrommn/marksharc/pull/44)).

#### P2.4.1 — Enhance installer ([DEV-71](https://linear.app/psols/issue/DEV-71)) — Done

Extend P2.4 with the remaining Bash login-file backups and opt-in Fish
configuration cleanup. The [DEV-71 plan](archive/DEV-71-PLAN.md) covers migration,
rollback, and verification on clean and existing accounts.

#### P2.5 — Sync and doctor ([DEV-45](https://linear.app/psols/issue/DEV-45)) — Done

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** P2.4 ([DEV-44](https://linear.app/psols/issue/DEV-44))

**Goal:** Deliver cross-host pull with a behind-notice, and the health check.

**Scope**

- `marksharc sync`: framework, overlay, and extra repos; fast-forward only; report dirty, ahead, or diverged trees without touching them; then fetch pinned plugins and refresh caches.
- Notify: a throttled detached fetch, a status file, and a one-line notice in the next shell.
- `marksharc doctor`: stubs and links, missing commands for enabled modules, plugin clones, repo state, foreign lines in dotfiles, duplicate PATH entries, startup time against a budget.
- A minimal `marksharc update` (sync plus plugin pins). The full updater is P3.4.

**Tests**

- Sync specs against local bare repositories: clean fast-forward, dirty tree, diverged, offline.
- Notify throttle specs.
- One doctor spec per check, with fixtures.

**Done when**

- A change pushed from the Mac reaches sol with one `marksharc sync`.
- sol shows the behind-notice before syncing.

**Outcome:** Implemented in [PR #5](https://github.com/markfrommn/marksharc/pull/5)
(merged). [DEV-45](https://linear.app/psols/issue/DEV-45) adds fast-forward-only sync, pinned plugin refresh, a
throttled detached behind check, minimal update, and doctor diagnostics. Local
bare-repository tests exercise a pushed change, a subsequent PTY notice and sync;
the actual Mac-to-sol transfer and notice remain unverified on those hosts.
The renderer remains P3.1; MVP refreshes the existing caches and environment ID.

#### P2.6 — Cutover: run hosts from marksharc ([DEV-46](https://linear.app/psols/issue/DEV-46)) — Done

- **Repo:** mark-desktop-files and marksharc
- **Estimate:** 3
- **Depends on:** P1.7 ([DEV-40](https://linear.app/psols/issue/DEV-40)), P2.3 ([DEV-43](https://linear.app/psols/issue/DEV-43)), P2.5 ([DEV-45](https://linear.app/psols/issue/DEV-45))

**Goal:** Meet the MVP success criterion: zsh sessions run from the new repo on every regular host.

**Scope**

- Switch the overlay to consume the public modules; private modules stay in the overlay.
- Run `install.sh` on each host; it replaces the `~/.zshenv` link and supersedes `link-cleanup` and `mdf-sync`.
- Convert the foreign lines `doctor` finds (pnpm, Docker Desktop, JetBrains Toolbox, Codex, `~/.local/bin`) into modules or overlay lines.
- Roll out in order: Mac, sol, the other regular hosts, then occasional hosts as they are visited.
- Document rollback: `marksharc uninstall` restores the previous stubs; `config/zsh` stays in `mark-desktop-files` until Phase 6.

**Tests**

- `marksharc doctor` is clean on each host.
- The contract suite passes when run locally on a macOS and a Linux host.

**Done when**

- Every regular host runs zsh from `marksharc`.
- Nothing sources `mark-desktop-files/config/zsh`.
- One week of normal use on the Mac and sol without a rollback.

**Outcome:** Completed in [PR #6](https://github.com/markfrommn/marksharc/pull/6) and marked Done in Linear. Follow-up doctor test improvements were split into [DEV-66](https://linear.app/psols/issue/DEV-66) (W2) and [DEV-67](https://linear.app/psols/issue/DEV-67) (W1).

#### P2.7 — User documentation and spec migration ([DEV-47](https://linear.app/psols/issue/DEV-47)) — Done

- **Repo:** marksharc
- **Estimate:** 5
- **Depends on:** P2.4 ([DEV-44](https://linear.app/psols/issue/DEV-44))
- **Linear milestone:** `6. Cleanup/Wrapup`

**Goal:** Give users and contributors the documents [DEV-33](https://linear.app/psols/issue/DEV-33) asks for.

**Scope**

- README: a quickstart. What it is, requirements, Day 0 install, Day 1 use (modules, overlay, reload), Day 2 (sync, update, doctor).
- `docs/`, for users: a user guide, a command reference, a configuration reference, a module reference generated from each `module.conf`, and per-shell notes.
- `docs/`, for developers: architecture and code flow, writing a module (including the wrapper contract and private modules), design rules, and the testing guide.
- Rewrite `MARKSHARC-SPEC.md` as a current-state contract that agents can use, with a routing table into `docs/`; the original design moves to `specs/archive/`.
- This plan stays open for context until the retrospective; its final retirement is [DEV-88](https://linear.app/psols/issue/DEV-88).
- Close out `docs/zsh-bugs-and-bogons.md` and the fish gap documents in `mark-desktop-files`: each item resolved, or carried into an issue.

**Tests**

- A docs check in CI that the module reference matches the modules present, and that relative links resolve.

**Done when**

- Someone following only the README installs successfully in a clean container.

**Outcome:** Delivered in [PR #44](https://github.com/markfrommn/marksharc/pull/44). The README and `docs/` pages, the generated module reference, the current-state specification and the CI docs checks are in place. The README's clone and `curl | sh` blocks both installed in a fresh `ubuntu:24.04` container. The legacy lists are closed out; what was carried is in [DEV-89](https://linear.app/psols/issue/DEV-89), [DEV-90](https://linear.app/psols/issue/DEV-90), [DEV-91](https://linear.app/psols/issue/DEV-91) and a checklist on [DEV-73](https://linear.app/psols/issue/DEV-73).

**Task plan and closeout record:** [DEV-47-PLAN.md](archive/DEV-47-PLAN.md).

#### P2.8 — Test coverage to 90% of the contract inventory ([DEV-48](https://linear.app/psols/issue/DEV-48)) — Done

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** P2.3 ([DEV-43](https://linear.app/psols/issue/DEV-43))

**Goal:** Reach the MVP test goal, measured against a written inventory.

**Scope**

- Write `tests/README.md`: a table of module, behaviour, and the spec that exercises it.
- Fill gaps until at least 90% of listed behaviours have a spec.
- Add Linux-specific cases and the PTY cases.
- Add the advisory startup-time check.

**Tests**

- The inventory itself is checked in CI: every listed spec file exists.

**Done when**

- The inventory shows 90% or more covered.
- CI is green on both platforms.

**Outcome:** Completed in [PR #34](https://github.com/markfrommn/marksharc/pull/34) and marked Done in Linear (contract inventory, Linux/PTY coverage, and `tests/bench-startup` benchmark).

### Phase 3: Modernization

#### P3.1 — Declarative env and the renderer ([DEV-49](https://linear.app/psols/issue/DEV-49)) — Done

- **Repo:** marksharc
- **Estimate:** 5
- **Depends on:** P2.6 ([DEV-46](https://linear.app/psols/issue/DEV-46))

**Goal:** Move env, PATH, aliases, and generated completions into directives rendered per shell.

**Scope**

- Implement the `env`, `path`, `alias`, and `completion` directives and the `when` guards.
- `marksharc render` writes `env.zsh` and generated completions to the cache, with a render id and staleness detection.
- Convert modules from `env.zsh` to `module.conf` lines; keep native code where directives cannot express it.
- Support overlay `path`, `env`, `alias`, and `tiers` lines.
- Remove the compatibility host-fact names.

**Tests**

- Renderer golden tests (conf in, `env.zsh` out).
- Tokeniser cases: quotes, spaces, `~`, `$NAME`, hostile values.
- Guard semantics.
- PATH and env parity before and after conversion.

**Done when**

- PATH and env are identical before and after on the Mac and sol.
- Startup time is equal or better.

**Outcome:** Implemented in [PR #7](https://github.com/markfrommn/marksharc/pull/7).
The renderer covers declarative env, PATH, aliases, completions, guards, overlay tiers,
render ids, stale refresh, transactional reload, and cache recovery. Local gates pass:
lint 69 files; zsh 399 examples with zero failures and one Apple-Terminal platform skip;
contract 4/4, install 46/46, repository 26/26, and fresh-HOME install e2e. Independent
quality review is clean after all findings were fixed and re-reviewed; stack-check passes.
Final matched 30-round warm-start medians improved from 55.63 to 43.34 ms batch and from
130.54 to 121.16 ms interactive. The real cwf shell-integration contract passes through
render and cached init. Hosted macOS/Ubuntu CI and install e2e pass. The operator
confirmed the live before-and-after PATH and environment comparison on Mac and sol.
The operator approved skipping live `herdr completion zsh` verification.

#### P3.2 — Bash environment parity ([DEV-50](https://linear.app/psols/issue/DEV-50)) — Done

- **Repo:** marksharc
- **Estimate:** 2
- **Depends on:** P3.1 ([DEV-49](https://linear.app/psols/issue/DEV-49))

**Goal:** Give bash, and agents that run bash, the same PATH and env as zsh.

**Scope**

- Add the bash emitter, `core/bash/env.bash`, and `bashrc.bash`.
- The installer writes `~/.bashrc` and `~/.bash_profile` stubs.
- Add the `agent.bash_env` option.
- Document running agents with `SHELL=/bin/bash`.

**Tests**

- Contract specs: `bash -c`, `bash -lc`, and `BASH_ENV` runs get the same PATH and env as zsh, with no output.

**Done when**

- Claude Code and Codex started with `SHELL=/bin/bash` see the same PATH and tool env as zsh.

**Outcome:** Implemented in [PR #9](https://github.com/markfrommn/marksharc/pull/9).
The Bash emitter and loaders share the renderer's module and overlay
inputs with zsh. The installer records and restores both Bash startup files, including
when upgrading a zsh-only install. `agent.bash_env` enables the noninteractive hook.
The cross-shell contract exercises the installed Bash profile, the hook and inherited
startup. Agent launches are represented by child-shell stubs. The independent review
and stack-check pass. Local checks cover 422 zsh examples with one platform skip,
30 contract, 52 install and 26 repository examples. The [implementation CI run](https://github.com/markfrommn/marksharc/actions/runs/45140522192)
passed the full suites and install e2e on macOS and Ubuntu.

#### P3.2.5 — Doctor Bash stub recognition and provider migration diagnostics ([DEV-68](https://linear.app/psols/issue/DEV-68)) — Done

- **Repo:** marksharc
- **Estimate:** 2
- **Depends on:** P3.1 ([DEV-49](https://linear.app/psols/issue/DEV-49))
- **Task plan:** [DEV-68-PLAN.md](archive/DEV-68-PLAN.md)

**Outcome:** Completed in [PR #12](https://github.com/markfrommn/marksharc/pull/12). `marksharc doctor` verifies installer-managed Bash stubs by manifest checksum (eliminating the false-positive foreign-dotfile report) and detects legacy `.provider` files for an enabled `cc-providers` module.

#### P3.3 — Write-once commands and shims ([DEV-51](https://linear.app/psols/issue/DEV-51)) — Done

- **Repo:** marksharc
- **Estimate:** 5
- **Depends on:** P3.1 ([DEV-49](https://linear.app/psols/issue/DEV-49))

**Goal:** Implement complex commands once as executables that every shell can call.

**Scope**

- Add the `MARKSHARC_DIRECTIVES` side channel and the zsh applier.
- Promote `cwf-new`, `gwt-clean`, `repo-sync`, ssh-agent discovery, `clean-ssh-agents`, and the docker helpers to `bin/` executables. Write a wrapper only where caller state changes.
- Run the `cwf-new` and `gwt-clean` hooks as executables.
- Move provider files to the conf format.
- Generate shims for `claude<p>`, `models<p>`, `herdr-<s>`, and `collie-<s>` into the per-host cache `bin`. Shims hold no secrets.

**Tests**

- Applier specs: encoding, hostile values, unknown directives ignored with a warning.
- Per-command specs, now invoking the executable.
- Shim specs: no secret in the file, correct permissions, callable from bash.

**Done when**

- Every listed command works from zsh and from `bash -c`.
- The old functions are removed.

**Outcome:** Implemented in [PR #8](https://github.com/markfrommn/marksharc/pull/8). [DEV-51](https://linear.app/psols/issue/DEV-51) delivers write-once commands, caller-state directives, executable hooks, data-only
providers and private generated shims. Local checks and hosted macOS/Ubuntu checks and install e2e
pass; [the task plan](archive/DEV-51-PLAN.md) records validation and migration details. Live external service
contracts remain unverified beyond stubs and disposable repositories.

#### P3.3.1 — Migrate private overlay providers and CWF hook ([DEV-69](https://linear.app/psols/issue/DEV-69)) — Done

- **Repo:** mark-desktop-files
- **Estimate:** 2
- **Related:** P3.3 ([DEV-51](https://linear.app/psols/issue/DEV-51)), P3.2.5 ([DEV-68](https://linear.app/psols/issue/DEV-68))

**Outcome:** Marked Done in Linear. Migrated the author's private overlay provider definitions from legacy `.provider` files to data-only `.conf` files and converted the `core-platform` `cwf-new` post-create hook to an executable hook matching the [DEV-51](https://linear.app/psols/issue/DEV-51) contract.

#### P3.4 — Bootstrap, unified update, and explicit installers ([DEV-52](https://linear.app/psols/issue/DEV-52)) — Done

- **Repo:** marksharc
- **Estimate:** 5
- **Depends on:** P3.1 ([DEV-49](https://linear.app/psols/issue/DEV-49))

**Goal:** Replace the scattered Day 0 and Day 2 scripts with three commands.

**Scope**

- Implement the `package`, `update`, and `installer` directives.
- `marksharc bootstrap`: generate a Brewfile and run `brew bundle` on macOS and Linuxbrew; print and confirm apt or dnf commands.
- Move the personal package lists from `bootstrap-mac*.sh`, `basepkgs.sh`, `go_installs.sh`, and `uv_setup.sh` into overlay bundles.
- `marksharc update`: ordered steps, `--list`, `--only`, `--dry-run`, and a per-step result summary.
- `marksharc install <name>` for krew, gvm, WezTerm terminfo, pyenv, and nvm; remove the `install-*` functions.
- Retire `bin/do_updates.sh`.

**Tests**

- Brewfile generation golden tests.
- Update runner specs with stub commands: one failing step does not stop the rest; `--only`; `--dry-run`.
- Installer registry specs.

**Done when**

- A new macOS host and a new Ubuntu host come up from zero with `install.sh` and `marksharc bootstrap`.
- `marksharc update` replaces `do_updates.sh` on the Mac and sol.

The [task plan](archive/DEV-52-PLAN.md) records the framework and overlay verification. The personal
bundles and legacy entry points live in `mark-desktop-files`. The overlay cutover follows the
framework delivery, and [DEV-59](https://linear.app/psols/issue/DEV-59) removes the retired script paths.

**Outcome:** The framework is implemented in [PR #11](https://github.com/markfrommn/marksharc/pull/11).
Hosted macOS and Ubuntu checks passed. Apply the companion overlay after deploying the framework.
Live package provisioning and the updater cutover on the Mac and sol remain unverified.
[Companion overlay PR #19](https://github.com/markfrommn/mark-desktop-files/pull/19)

#### P3.5 — Multiplexer adapters and mux-aware X11 ([DEV-53](https://linear.app/psols/issue/DEV-53)) — Done

- **Repo:** marksharc
- **Estimate:** 5
- **Depends on:** P2.6 ([DEV-46](https://linear.app/psols/issue/DEV-46))

**Goal:** Put multiplexers behind one interface so the next one is a single file.

**Scope**

- Define the adapter interface: `detect`, `set_titles`, `refresh_env`, `sessions`.
- Write adapters for tmux, herdr (TUI and app/core), WezTerm, and the plain terminal.
- Have `titles` compute its strings once and pass them to every active adapter.
- Generalise `fix-tmux` into `refresh_env`; run it automatically where the multiplexer offers an attach hook.
- Have `x11` ask the adapter for the client DISPLAY before guessing.
- Write "writing a mux adapter" docs; note what Rex and Orca would need.

**Tests**

- One adapter contract spec, run against every adapter with stub CLIs.
- The byte-exact title specs, carried over.
- Nested detection specs.

**Done when**

- Titles and env refresh work in tmux, the herdr TUI, the herdr app, and WezTerm, locally and over ssh to sol.
- DISPLAY is correct after re-attaching a forwarded session.

**Notes:** Session attach shims depend on P3.3; if P3.3 has not landed, keep the generated functions and convert later.

Task plan and provider research are in [DEV-53-PLAN.md](archive/DEV-53-PLAN.md) and [Mux adapters](../docs/MUX-ADAPTERS.md).

#### P3.6 — Interactive upgrades ([DEV-54](https://linear.app/psols/issue/DEV-54)) — Done

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** P2.6 ([DEV-46](https://linear.app/psols/issue/DEV-46))

**Goal:** Add the modern interactive layer chosen in the interview.

**Scope**

- Add `zsh-autosuggestions` and `zsh-syntax-highlighting` as pinned plugin modules at order 90+. Check their interplay with fzf-tab and the atuin keybindings.
- Back the `ls` helpers with eza and the ps helpers with procs when installed, with the native versions as fallback. Bare `ls` and `ps` stay untouched.
- Add the `theme` module: vivid `LS_COLORS`, bat as man pager, an opt-in delta include for git, fzf defaults and previews.
- Declare the packages.

**Tests**

- Fallback specs: tool missing means native behaviour.
- Alias expansion specs.
- A plugin load-order spec.

**Done when**

- Enabled on the Mac and sol.
- The startup budget is still met.

**Outcome:** The `zsh-autosuggestions` (95, atuin-aware) and `zsh-syntax-highlighting` (99, last) plugin modules load through a core `_ms_plugins_load` helper; the ps helpers select with ps and draw with procs; the `theme` module sets cached vivid `LS_COLORS`, bat as man pager, an opt-in delta include and fzf defaults and previews in zsh and fish; `prompt-starship.config` selects a file or the bundled `rich` preset. All are enabled by default. Live on sol, startup rose about 33 ms, to a 302–353 ms warm doctor reading against the 500 ms budget. The [task plan](archive/DEV-54-PLAN.md) records the decisions and checks.

#### P3.7 — Carapace opt-in module and evaluation ([DEV-55](https://linear.app/psols/issue/DEV-55)) — Done

- **Repo:** marksharc
- **Estimate:** 2
- **Depends on:** P3.6 ([DEV-54](https://linear.app/psols/issue/DEV-54))

**Goal:** Make Carapace available and decide, from use, where it should be a default.

**Scope**

- Add `completion-carapace` for zsh, with options for bridges and excludes.
- Make it mutually exclusive with fzf-tab unless the overlay forces both.
- Use it for a week; write `docs/carapace-evaluation.md` with a recommendation per shell.

**Tests**

- Specs for the mutual exclusion and for a missing `carapace` binary.

**Done when**

- The module is created and in use.
- [DEV-73](https://linear.app/psols/issue/DEV-73) records the Carapace evaluation focus areas and user choices (retrospective evaluation moved from [DEV-55](https://linear.app/psols/issue/DEV-55) to [DEV-73](https://linear.app/psols/issue/DEV-73)).

**Outcome:** Added `modules/completion-carapace` (order 72, zsh-only, opt-in via `completion-carapace.enable` or explicit `module completion-carapace`) with `bridges` (default `zsh,fish,bash`), `excludes`, and `allow_fzf_tab` options, cached `carapace _carapace zsh` initialization, mutual exclusion with `completion-fzf-tab` (falling back silently to fzf-tab when `carapace` is missing), session switching via `completion-ui` / `MARKSHARC_COMPLETION_UI` suggesting `exec zsh -l`, `doctor` diagnostics, and `package brew carapace`. Evaluation focus areas were added to [DEV-73](https://linear.app/psols/issue/DEV-73). See [DEV-55-PLAN.md](archive/DEV-55-PLAN.md).

#### P3.8 — Push sync: poll-pull timer and ssh fan-out ([DEV-56](https://linear.app/psols/issue/DEV-56)) — Done

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** P2.5 ([DEV-45](https://linear.app/psols/issue/DEV-45))

**Goal:** Let a change reach other hosts without logging in to each one.

**Scope**

- `marksharc sync --auto`: quiet, locked, logs to the state dir, skips dirty trees.
- `marksharc sync timer on|off`: a launchd agent on macOS, a systemd user timer on Linux.
- Add the `hosts.conf` inventory to the overlay.
- `marksharc push [host…]`: run sync over ssh in parallel with a timeout; print a per-host result table.

**Tests**

- Auto-mode specs: lock, dirty tree skipped.
- Unit file golden tests.
- Push specs with a stub `ssh`.

**Done when**

- A commit pushed from the Mac reaches sol within the timer interval with no action.
- `marksharc push` updates every reachable regular host.

**Outcome:** Implemented in [DEV-56](https://linear.app/psols/issue/DEV-56) (task plan [DEV-56-PLAN.md](archive/DEV-56-PLAN.md)): `marksharc update` adds `-y`/`--yes` (passed only to commands that accept it, never `brew upgrade`) and `--system` (Linux `apt`/`dnf`/`yum` via `sudo`, no-op on macOS); `marksharc sync` adds `--auto` (quiet, flock-locked, logged to state dir, skips dirty trees), `--update [--system] [-y]`, and `timer on|off|status` (launchd plist on macOS, systemd user units on Linux, rejecting `--update`/`--system`); the overlay gains `hosts.conf` with `marksharc hosts populate` (`gum`/`fzf` picker over `~/.ssh/config` and `hc machine ls --json`); and `marksharc push` fans out `marksharc sync [--update] [--system] [-y]` over SSH in parallel with per-host timeouts, regex host matching, and a result table. Live Mac-to-sol timer and SSH push runs remain manual acceptance steps after merge.

#### P3.9 — Launch commands ([DEV-78](https://linear.app/psols/issue/DEV-78), [DEV-79](https://linear.app/psols/issue/DEV-79), [DEV-74](https://linear.app/psols/issue/DEV-74), [DEV-75](https://linear.app/psols/issue/DEV-75), [DEV-76](https://linear.app/psols/issue/DEV-76)) — Done

- **Repo:** marksharc
- **Estimate:** 15 across five entries
- **Depends on:** P3.3 ([DEV-51](https://linear.app/psols/issue/DEV-51)), P3.5 ([DEV-53](https://linear.app/psols/issue/DEV-53)), P3.8 ([DEV-56](https://linear.app/psols/issue/DEV-56))

**Goal:** Open a terminal session on any host, in a directory, a repository, or a new `cwf` worktree, under whichever multiplexer is in use, and close it when the work is merged.

| Entry  | Issue                                           | Delivers                                                                                                          | Estimate | Depends on       |
| ------ | ----------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- | -------- | ---------------- |
| P3.9.0 | [DEV-78](https://linear.app/psols/issue/DEV-78) | The design: [LAUNCH-SPEC.md](LAUNCH-SPEC.md) and [LAUNCH-PLAN.md](LAUNCH-PLAN.md)                                 | 3        | P3.3, P3.5, P3.8 |
| P3.9.1 | [DEV-79](https://linear.app/psols/issue/DEV-79) | A shared picker, host-to-machine resolution, adapter launch operations, and the remaining live multiplexer checks | 3        | P3.9.0           |
| P3.9.2 | [DEV-74](https://linear.app/psols/issue/DEV-74) | `launch-session`, launch metadata, and run-after-init                                                             | 3        | P3.9.1           |
| P3.9.3 | [DEV-75](https://linear.app/psols/issue/DEV-75) | `launch-repo` and the cached repository inventory                                                                 | 3        | P3.9.2           |
| P3.9.4 | [DEV-76](https://linear.app/psols/issue/DEV-76) | `cwf-new` launch options, `gwt-clean` launched mode, and the `exit` directive                                     | 3        | P3.9.3           |

Scope, tests, and done-when for each entry are in [LAUNCH-PLAN.md](LAUNCH-PLAN.md).

**Outcome (P3.9.0–P3.9.4):** All five launch entries are **Done** ([PR #24](https://github.com/markfrommn/marksharc/pull/24) [DEV-78](https://linear.app/psols/issue/DEV-78), [PR #25](https://github.com/markfrommn/marksharc/pull/25) [DEV-79](https://linear.app/psols/issue/DEV-79), [PR #26](https://github.com/markfrommn/marksharc/pull/26) [DEV-74](https://linear.app/psols/issue/DEV-74), [PR #27](https://github.com/markfrommn/marksharc/pull/27) [DEV-75](https://linear.app/psols/issue/DEV-75), [PR #28](https://github.com/markfrommn/marksharc/pull/28) [DEV-76](https://linear.app/psols/issue/DEV-76)). [DEV-78](https://linear.app/psols/issue/DEV-78) reviewed [DEV-74](https://linear.app/psols/issue/DEV-74), [DEV-75](https://linear.app/psols/issue/DEV-75), and [DEV-76](https://linear.app/psols/issue/DEV-76) as one design and recorded the `hc`, Herdr TUI, and tmux launch behaviour, including live checks against the Herdr app that settled placement by `herdr.space` label. Operator decisions: the names `launch-session` and `launch-repo`; `cwf-new` runs inside the launched terminal; a foundation issue ([DEV-79](https://linear.app/psols/issue/DEV-79)) preceded [DEV-74](https://linear.app/psols/issue/DEV-74).

#### P3.12 — Housekeeping, release versioning, and CHANGELOG backfill ([DEV-77](https://linear.app/psols/issue/DEV-77)) — Done

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** P2.4 ([DEV-44](https://linear.app/psols/issue/DEV-44)), P2.4.1 ([DEV-71](https://linear.app/psols/issue/DEV-71))
- **Linear milestone:** `6. Cleanup/Wrapup`

**Outcome:** Marked Done in Linear. Backfilled `CHANGELOG.md` from PR history in reverse chronological order (`0.<pr>.0` release entries citing Linear issue keys) with Keep a Changelog guidance for future agents.

### Phase 4: Fish

#### P4.1 — Fish core: loader, rendered env, plugin loader ([DEV-57](https://linear.app/psols/issue/DEV-57)) — Done

- **Repo:** marksharc
- **Estimate:** 5
- **Depends on:** P3.1 ([DEV-49](https://linear.app/psols/issue/DEV-49))
- **Task plan:** [DEV-57-PLAN.md](archive/DEV-57-PLAN.md)

**Goal:** Give fish the same foundation as zsh.

**Scope**

- Add the fish emitter (`env.fish`).
- Write `core/fish` and have the installer write the `conf.d` stub.
- Implement session classes, the fish plugin loader with pins for nvm.fish and fzf.fish, the fish directive applier, and reload.
- Extend the contract suite to fish.

**Tests**

- Contract specs: fish PATH and env match zsh; agent and batch startup are silent.
- Plugin loader and applier specs.

**Done when**

- A fish session on the Mac has the same PATH and env as zsh.

**Outcome:** Implemented in [PR #10](https://github.com/markfrommn/marksharc/pull/10).
The hosted macOS and Ubuntu checks pass the shared environment and startup contracts.
Native fish module migration and legacy config retirement remain in P4.2.

#### P4.2 — Fish modules and retirement of the old fish config ([DEV-58](https://linear.app/psols/issue/DEV-58)) — Done

- **Repo:** marksharc
- **Estimate:** 5
- **Depends on:** P4.1 ([DEV-57](https://linear.app/psols/issue/DEV-57)), P3.3 ([DEV-51](https://linear.app/psols/issue/DEV-51))

**Goal:** Make fish a daily-driver shell on the new structure.

**Scope**

- Add `init.fish` and `functions/fish/` to each module that needs them: navigation, ls and ps helpers, node-nvm, go-gvm, python, titles and mux hooks, history-atuin, prompt, zoxide, direnv, greeting.
- Call write-once commands through applier wrappers.
- Add completions.
- Replace `test_parity.py` with fishtape units.
- Preserve doctor detection of foreign `config.fish` while recognizing only the
  installer-owned `conf.d/00-marksharc.fish` stub by its manifest checksum. Add
  fixtures for unchanged, modified, missing, and foreign fish files when changing
  fish installation or retirement behavior.
- Publish a parity table in the docs.
- Remove the fisher dependency.

**Tests**

- fishtape units per module.
- The contract suite, including fish.

**Done when**

- The parity table marks every MVP module as supported, native-equivalent, or not applicable.
- Fish is usable for a normal working day on the Mac and sol.

**Outcome:** Implemented in [PR #13](https://github.com/markfrommn/marksharc/pull/13); task plan
[DEV-58-PLAN.md](archive/DEV-58-PLAN.md). [docs/fish.md](../docs/fish.md) holds the parity table and the
retirement steps. The hosted macOS and Ubuntu checks pass, including the fishtape units. Daily use
on the Mac and sol is a manual acceptance step after merge.

### Phase 6: Cleanup and Wrapup

#### WY — Remove shell support from mark-desktop-files ([DEV-59](https://linear.app/psols/issue/DEV-59)) — Backlog

- **Repo:** mark-desktop-files
- **Estimate:** 3
- **Depends on:** P2.6 ([DEV-46](https://linear.app/psols/issue/DEV-46)), P3.2 ([DEV-50](https://linear.app/psols/issue/DEV-50)), P3.2.5 ([DEV-68](https://linear.app/psols/issue/DEV-68)), P4.2 ([DEV-58](https://linear.app/psols/issue/DEV-58))

**Goal:** Finish the move: the private repo keeps only the overlay and non-shell files.

**Scope**

- Delete `config/zsh`, `config/fish`, `tests/shell`, the migrated shell docs, `etc/zsh*`, the old bash and sh startup files, `bin/do_updates.sh`, and the migrated bootstrap scripts.
- Decide the csh files (`.cshrc`, `.login`, `usr/local/etc/csh.*`, `etc/csh.cshrc.user`): delete unless a host still uses csh.
- Update `homefiles.lst`, the Makefile, and the README. The `mdflinks*.tar` bundles need no rebuild: PSOLS-46 replaced them with the overlay's `mdf` module.
- Bring `docs/marksharc-overlay.md` in line with the shipped layout.
- Keep the `marksharc/` overlay.

**Tests**

- A check that no shell startup code remains outside `marksharc/`.
- A fresh-host check in a disposable home that exercises the retained overlay, including a host override and a private module.

**Done when**

- A fresh host is set up with `mark-desktop-files` plus `marksharc` and nothing else.

#### W1 — Test doctor against a real compinit prompt ([DEV-67](https://linear.app/psols/issue/DEV-67)) — Done

- **Repo:** marksharc
- **Related:** P2.6 ([DEV-46](https://linear.app/psols/issue/DEV-46)), W2 ([DEV-66](https://linear.app/psols/issue/DEV-66))

**Goal:** Have `marksharc doctor` detect and quote an interactive startup blocked on a `compinit` or `zsh-newuser-install` prompt rather than waiting out the 5 s timeout, and test a real insecure-directory `compinit` prompt deterministically on macOS and Linux.

**Scope**

- Update `core/cli/doctor` to recognize blocked input prompts and report the prompt line without waiting for `doctor.startup_timeout_ms`.
- Add a cross-platform `doctor_spec.sh` fixture with an insecure `FPATH` directory invoking `compinit`, and confirm a marksharc-managed shell never hits global `compinit`.
- Revisit the `skip_global_compinit=1` workaround added to `timing_failure_case` in [DEV-46](https://linear.app/psols/issue/DEV-46).

**Done when**

- A spec exercises a real `compinit` insecure-directory prompt on macOS and Linux, and doctor's report names the blocked prompt.

**Outcome:** Delivered in [PR #37](https://github.com/markfrommn/marksharc/pull/37). `doctor` quotes a blocked `compinit` or `zsh-newuser-install` prompt after 250 ms without further output and terminates the blocked shell. Specs use a real insecure-directory prompt and a real new-user menu. The plain startup-failure case keeps its `skip_global_compinit` guard, so host directory permissions cannot change what it tests.

#### W2 — Eliminate 5 s Linux startup timeouts in doctor specs ([DEV-66](https://linear.app/psols/issue/DEV-66)) — Done

- **Repo:** marksharc
- **Related:** P2.6 ([DEV-46](https://linear.app/psols/issue/DEV-46)), W1 ([DEV-67](https://linear.app/psols/issue/DEV-67))

**Goal:** Stop five `doctor_spec.sh` cases (`altered_stub_case`, `duplicate_path_case`, `env_id_case`, `zdot_case`, `host_override_case`) from waiting out the full 5 s interactive-startup timeout on Debian/Ubuntu Linux.

**Scope**

- Provide a shared fixture helper for bare `ZDOTDIR` doctor specs (coordinated with [DEV-67](https://linear.app/psols/issue/DEV-67)'s blocked-prompt handling) so specs that do not test startup timeouts finish without blocking on `zsh-newuser-install` or Ubuntu's global `compinit`.

**Done when**

- No doctor spec waits for the startup timeout unless it is testing the timeout; Linux and macOS runtimes are comparable.

**Outcome:** Delivered in [PR #42](https://github.com/markfrommn/marksharc/pull/42). A shared minimal `.zshenv` fixture keeps bare `ZDOTDIR` cases from reaching the new-user menu or the global `compinit`; the real prompt and timeout examples stay in the suite.

#### WX — User experience retrospective ([DEV-73](https://linear.app/psols/issue/DEV-73)) — Backlog

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** P2.4 ([DEV-44](https://linear.app/psols/issue/DEV-44)), P2.4.1 ([DEV-71](https://linear.app/psols/issue/DEV-71))
- **Related:** P3.7 ([DEV-55](https://linear.app/psols/issue/DEV-55)), P2.7 ([DEV-47](https://linear.app/psols/issue/DEV-47))

**Goal:** Conduct a 1–2 week daily-use retrospective and user interview across shells, including the Carapace evaluation deferred from [DEV-55](https://linear.app/psols/issue/DEV-55).

**Scope**

- Evaluate Carapace vs `completion-fzf-tab` as default UI, default `bridges` (`zsh,fish,bash` vs narrowing/adding `inshellisense`), recommended `excludes`, `allow_fzf_tab` combined mode, menu styling, and startup/tab latency.
- Confirm with real tools the three checks carried from [DEV-47](https://linear.app/psols/issue/DEV-47), on the Mac and a Linux host: nvm switching and download in fish; `cwf-new` sessions and Herdr titles; forwarded SSH agent repair after a tmux reattach.
- Record recommendations per shell in `docs/marksharc-evaluation.md`.
- Spec and plan retirement is not part of this entry; WZ tracks it ([DEV-88](https://linear.app/psols/issue/DEV-88)).

**Done when**

- Retrospective review and interview are complete and `docs/marksharc-evaluation.md` records per-shell recommendations.

#### W3 — pager module overwrites MANPATH ([DEV-70](https://linear.app/psols/issue/DEV-70)) — Done

- **Repo:** marksharc
- **Found in:** P4.2 ([DEV-58](https://linear.app/psols/issue/DEV-58))

**Goal:** Stop `modules/pager` from replacing `MANPATH` outright (which hides Homebrew man pages set by `brew` at order 10 and disables PATH-derived `share/man` search).

**Scope**

- Update `modules/pager/init.zsh` and `modules/pager/init.fish` (and verify Bash parity) to extend `MANPATH` while preserving earlier entries and an empty entry for system/PATH-derived lookup, adding `/usr/local/man` only when it exists and is absent.
- Update zsh and Fish pager unit tests.

**Done when**

- With `brew` enabled, `man` finds Homebrew and PATH-derived man pages in zsh and Fish, and both shells produce the same `MANPATH`.

**Outcome:** Delivered in [PR #38](https://github.com/markfrommn/marksharc/pull/38) for zsh, fish and Bash, which carried the same overwrite. Earlier entries stay first, each appears once, and one empty entry ends the list so `man` keeps its default and PATH-derived search.

#### WZ — Spec closeout ([DEV-88](https://linear.app/psols/issue/DEV-88)) — Backlog

- **Repo:** marksharc
- **Depends on:** P2.4 ([DEV-44](https://linear.app/psols/issue/DEV-44)), P2.4.1 ([DEV-71](https://linear.app/psols/issue/DEV-71))

**Goal:** Retire the build-time plan and leave `specs/` with durable documents only.

**Scope**

- Create a generic `SPEC.md` that points to `docs/`, and a generic `PLAN.md` that names the Linear project as the authority for open work.
- Move `MARKSHARC-PLAN.md` and `MARKSHARC-SPEC.md` to `specs/archive/` and mark references to them as historical.
- Move any remaining per-issue plans to `specs/archive/`. All plans for finished issues are already there.

**Done when**

- `specs/` holds only `PLAN.md`, `SPEC.md`, the agent guide if it belongs there, and other durable specs.

#### gwt-clean: the FORCE override ([DEV-89](https://linear.app/psols/issue/DEV-89)) — Backlog

- **Repo:** marksharc
- **Found in:** P2.7 ([DEV-47](https://linear.app/psols/issue/DEV-47))

**Goal:** Remove the undocumented `FORCE` environment variable from `gwt-clean`, or make it a documented, tested flag. The choice is open.

**Scope**

- With `FORCE` set, an unmerged branch loses its worktree and a dirty base repository is accepted. The two worktree bypasses have no effect, because a later recheck refuses.
- Correct the two swapped messages for a failed `git status` and a dirty worktree.

**Done when**

- The override is gone, or documented and covered in `modules/git-worktree/tests/cleanup_spec.sh`; nothing is destroyed before every check has passed.

#### git-managed and git-unmanaged ignore a helper failure ([DEV-90](https://linear.app/psols/issue/DEV-90)) — Backlog

- **Repo:** marksharc
- **Found in:** P2.7 ([DEV-47](https://linear.app/psols/issue/DEV-47))

**Goal:** Make the zsh functions return the helper's failure status, as the Bash and fish versions do.

**Done when**

- A spec covers the failure case, such as running outside a repository, in all three shells.

#### launch-repo --base-only under Carapace and dash ([DEV-95](https://linear.app/psols/issue/DEV-95)) — Backlog

- **Repo:** marksharc
- **Related:** L8.3 ([DEV-87](https://linear.app/psols/issue/DEV-87))

**Goal:** Offer base repositories only for `launch-repo --base-only` when Carapace runs the helper through dash.

**Scope**

- Carapace passes the flag as `C_FLAG_BASE-ONLY`. dash drops that name before `core/cli/complete` can translate it, so the rendered YAML has to carry the flag another way.
- CI skips the real-Carapace example on both platforms; run it on a host where `/bin/sh` is dash.

**Done when**

- The example at `tests/spec/contract/carapace_completions_spec.sh:548` passes with dash and with bash as `/bin/sh`, and one CI job runs it.

#### Overlay: fish and Bash halves for convoy, site-bac and envman ([DEV-91](https://linear.app/psols/issue/DEV-91)) — Backlog

- **Repo:** mark-desktop-files
- **Found in:** P2.7 ([DEV-47](https://linear.app/psols/issue/DEV-47))
- **Related:** WY ([DEV-59](https://linear.app/psols/issue/DEV-59))

**Goal:** Close the remaining zsh-only gaps in the private overlay.

**Done when**

- Each of the three is ported, or recorded as zsh-only on purpose.

### Phase 5: Later

#### L1 — Cloud and Kubernetes module ([DEV-60](https://linear.app/psols/issue/DEV-60)) — Deferred

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** P3.1 ([DEV-49](https://linear.app/psols/issue/DEV-49))

**Goal:** Optional `cloud` module for kubectl, krew, kubectx and kubens, gcloud, aws, and helm.

**Scope**

- Paths, cached completions, and the krew installer.
- Check whether Carapace already covers the completions before writing any.

**Tests**

- Specs for a host with none of the tools installed.

**Done when**

- Decided when cloud CLI use returns; history shows near zero today.

#### L2 — Interactive Bash design and delivery ([DEV-61](https://linear.app/psols/issue/DEV-61), [DEV-80](https://linear.app/psols/issue/DEV-80)–[DEV-83](https://linear.app/psols/issue/DEV-83)) — Done

- **Repo:** marksharc
- **Estimate:** 5 (design) + 20 across four implementation PRs
- **Depends on:** P3.2 ([DEV-50](https://linear.app/psols/issue/DEV-50)), P3.2.5 ([DEV-68](https://linear.app/psols/issue/DEV-68))

**Goal:** Deliver substantially equivalent public interactive Bash 4.4+ behavior while keeping Bash 3.2 environment-only compatibility.

**Scope**

- [BASH-SPEC.md](BASH-SPEC.md) defines Bash 4.4+ interaction, environment-only support
  on older versions and no automatic shell replacement.
- Reuse shared executables and starship/Atuin/zoxide/fzf/Carapace integrations; native
  wrappers and hooks supply caller/editor behavior. Optional recommended ble.sh >= 0.4
  supplies suggestions, highlighting and completion menus; Readline gaps are explicit.
- [DEV-61](https://linear.app/psols/issue/DEV-61) published the approved design/docs plus the Fish test-runner isolation fix ([PR #29](https://github.com/markfrommn/marksharc/pull/29), [DEV-61-PLAN.md](archive/DEV-61-PLAN.md)); [DEV-80](https://linear.app/psols/issue/DEV-80)–[DEV-83](https://linear.app/psols/issue/DEV-83) delivered and verified the full interactive runtime ([PR #30](https://github.com/markfrommn/marksharc/pull/30)–[PR #33](https://github.com/markfrommn/marksharc/pull/33)).

##### L2 implementation boundaries (all Done)

| Entry | Issue                                                                                  | Status                                                           | Scope                                                                                                               | Estimate | Depends on                                                                                                                                                                                         |
| ----- | -------------------------------------------------------------------------------------- | ---------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- | -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| L2.1  | [DEV-80](https://linear.app/psols/issue/DEV-80), [implementation plan](archive/DEV-80-PLAN.md) | Done ([PR #30](https://github.com/markfrommn/marksharc/pull/30)) | Runtime, rendered init/aliases/options, cache, hooks, reload, directive applier and six caller-state wrappers       | 5        | [DEV-61](https://linear.app/psols/issue/DEV-61), [DEV-50](https://linear.app/psols/issue/DEV-50), [DEV-68](https://linear.app/psols/issue/DEV-68), [DEV-51](https://linear.app/psols/issue/DEV-51) |
| L2.2  | [DEV-81](https://linear.app/psols/issue/DEV-81), [implementation plan](archive/DEV-81-PLAN.md) | Done ([PR #31](https://github.com/markfrommn/marksharc/pull/31)) | Starship, Atuin/native history, zoxide, direnv, mise and legacy manager adapters                                    | 5        | [DEV-80](https://linear.app/psols/issue/DEV-80), [DEV-72](https://linear.app/psols/issue/DEV-72)                                                                                                   |
| L2.3  | [DEV-82](https://linear.app/psols/issue/DEV-82), [implementation plan](archive/DEV-82-PLAN.md) | Done ([PR #32](https://github.com/markfrommn/marksharc/pull/32)) | Navigation and native public modules; titles/mux/ssh/X11; workflow/launch; notification and greeting                | 5        | [DEV-80](https://linear.app/psols/issue/DEV-80), [DEV-76](https://linear.app/psols/issue/DEV-76)                                                                                                   |
| L2.4  | [DEV-83](https://linear.app/psols/issue/DEV-83), [implementation plan](archive/DEV-83-PLAN.md) | Done ([PR #33](https://github.com/markfrommn/marksharc/pull/33)) | Completion, ble.sh/fzf integration, explicit interpreter CI matrix, doctor/user docs and final real-tool acceptance | 5        | [DEV-80](https://linear.app/psols/issue/DEV-80), [DEV-81](https://linear.app/psols/issue/DEV-81), [DEV-82](https://linear.app/psols/issue/DEV-82), [DEV-55](https://linear.app/psols/issue/DEV-55) |

#### L3 — Trial mise for version management ([DEV-62](https://linear.app/psols/issue/DEV-62)) — Done

- **Repo:** marksharc
- **Estimate:** 2
- **Depends on:** P2.6 ([DEV-46](https://linear.app/psols/issue/DEV-46))

**Goal:** Decide whether mise, for its multi-tool support, should take over from nvm, gvm, and pyenv. (The original "mise or fnm" scope narrowed to mise.)

**Scope**

- Measure startup cost of nvm and gvm today.
- Trial mise for Node, Go, and Python on one host.
- Consider the integration into the module framework, the fallback, and nvm/gvm muscle memory.
- Write a recommendation.

**Tests**

- None; this is an evaluation.

**Done when**

- A written decision; follow-up issues if the answer is yes.

**Outcome:** Yes, as an opt-in module. Evidence and decision in [DEV-62-PLAN.md](archive/DEV-62-PLAN.md): nvm and gvm cost about 3.5 ms at startup but about 1.9 s per `cd` into a `.nvmrc` directory; mise's hook costs about 30 ms and a shim about 27 ms per call. Operator decisions: approach A (a `mise` module owns the tools named in `mise.tools`, and the legacy modules stand aside per tool, with automatic fallback), shims for agent and batch shells, tools node, go, python, and ruby. Follow-up: L6.

#### L6 — Opt-in mise module ([DEV-72](https://linear.app/psols/issue/DEV-72)) — Done

- **Repo:** marksharc
- **Estimate:** 3
- **Depends on:** L3 ([DEV-62](https://linear.app/psols/issue/DEV-62))

**Goal:** Let a host hand node, Go, Python, and Ruby to mise, with nvm, gvm, and pyenv as the default and fallback.

**Scope**

- `modules/mise` (order 29) with options `tools`, `version_files`, `compat`, `auto_install`, `set_gobin`, and `hook`.
- Env phase: the shim directory in the `manager` tier in every session class, `MISE_*` exports from the options, and inherited nvm/gvm entries dropped for owned tools.
- Init phase: cached `mise activate zsh` with the hook on directory change only by default (`hook chpwd`: mise's `precmd` hook removed, a wrapper refreshes after `mise shell`, `use` and similar, `cd .` picks up a hand-edited config; `hook prompt` keeps mise's per-prompt hook; `hook off` uses shims only); optional `nvm` and `gvm` translation functions.
- `node-nvm`, `go-gvm`, and the pyenv branch of `python` stand aside for owned tools, including on reload.
- Doctor checks: mise missing for a non-empty `mise.tools`; a uv-format `~/.python-version` when python is owned.
- Day 2 directives (P3.4, landed): `installer mise installers/mise`, `package brew mise`, and an `update` step.
- Fish (P4.2, landed): `init.fish` with a directory-change-only `mise activate fish`, and the same stand-aside in the fish halves of `node-nvm` (including its `nvm.fish` plugin), `go-gvm`, and `python`.

**Tests**

- Temporary-HOME specs with a stub `mise`: empty `tools` changes nothing; `hook chpwd` leaves no mise `precmd` hook, and the wrapper refreshes after `mise shell` and `mise use`; stand-aside and fallback; session classes; stale-entry removal; compat translations; exports.

**Done when**

- On sol, an agent shell in a `.nvmrc` worktree gets that Node; the default Go beats Homebrew's `go` in every session class; doctor is clean; removing the option restores nvm, gvm, and pyenv.

**Outcome:** Implemented in the `mise` module with per-tool ownership, safe exports, manager-tier shims, cached activation with path-independent cache keys, directory-change-only hooks, compatibility functions, full reload/deactivation cleanup, and native zsh, fish, and Bash behavior. Legacy managers stand aside only for owned tools and return on empty tools or missing mise. Doctor, installer, package, update, migration, and fish plugin integration are included. The [task plan](archive/DEV-72-PLAN.md) records the behavior specs and live acceptance. `tests/check` passed with 486 zsh, 68 contract, 57 install, and 35 repository examples plus 582 fish assertions; the install E2E passed. Live zsh and fish checks selected the worktree Node and mise Go, restored legacy paths on fallback, and completed doctor with 0 issues and startup at 151.6 ms against the 500 ms budget.

#### L4 — Coexist install mode ([DEV-63](https://linear.app/psols/issue/DEV-63)) — Done

- **Repo:** marksharc
- **Estimate:** 2
- **Depends on:** P2.4 ([DEV-44](https://linear.app/psols/issue/DEV-44))

**Goal:** Let a new user try marksharc without giving up their existing zsh startup files.

**Scope**

- An `install.sh --coexist` mode that adds one source line to the existing `~/.zshenv` and `~/.zshrc` instead of redirecting `ZDOTDIR`.

**Tests**

- Installer specs for coexist install and uninstall.

**Done when**

- A user with an existing `~/.zshrc` keeps it working after install.

**Outcome:** Completed in [PR #35](https://github.com/markfrommn/marksharc/pull/35) and marked Done in Linear.

#### L5 — Generic agent instructions for the public repo ([DEV-64](https://linear.app/psols/issue/DEV-64)) — Done

- **Repo:** marksharc
- **Estimate:** 1
- **Depends on:** P2.7 ([DEV-47](https://linear.app/psols/issue/DEV-47)), P3.12 ([DEV-77](https://linear.app/psols/issue/DEV-77)), WX ([DEV-73](https://linear.app/psols/issue/DEV-73))
- **Linear milestone:** `6. Cleanup/Wrapup`
- **Task plan:** [DEV-64-PLAN.md](archive/DEV-64-PLAN.md)

**Goal:** Offer a provider-neutral `AGENTS.md` without committing personal agent configuration while keeping a cwf phase/phase-lite workflow swappable.

**Scope**

- `ai/AGENTS.md`, generated from a template and the repository's guidance slots, with the root `AGENTS.md` and `CLAUDE.md` tracked as links to it.
- `marksharc ai profile generic|cwf|cwft [variant]` and `marksharc ai render` (spec 6.17).
- The ignore rules still keep every render out; the settings source moves to `ai/cwf-settings.yaml`.

**Tests**

- `tests/spec/zsh/ai_spec.sh` for the command, with stub workflow tools; `tests/spec/repo/hygiene_spec.sh` for the tracked links, the ignore rules and a current guide.

**Done when**

- The file exists and the ignore rule still keeps personal agent config out.
- Switching profiles leaves `git status` empty and gives `git add -A` and `git add -u` nothing to stage.

**Outcome:** Delivered in [PR #45](https://github.com/markfrommn/marksharc/pull/45), ahead of the retrospective that it was planned to follow.

#### L8 — Declarative completions for marksharc, launch, and cwf-new ([DEV-84](https://linear.app/psols/issue/DEV-84)) — Done

- **Repo:** marksharc
- **Estimate:** 3 (design) + 9 across three implementation PRs
- **Depends on:** P2.4 ([DEV-44](https://linear.app/psols/issue/DEV-44))

**Goal:** Provide consistent, offline-safe completions for `marksharc`, `launch-session`, `launch-repo`, and `cwf-new` across native zsh, Bash 4.4+, Fish, and Carapace from one declarative `.comp` specification rendered by `marksharc render`.

**Scope**

- [COMPLETION-SPEC.md](COMPLETION-SPEC.md) defines the closed `.comp` line-directive vocabulary, the offline `core/cli/complete` dynamic candidate helper, four-target rendering (`zsh`, `Bash 4.4+`, `Fish`, `Carapace 1.8.5 YAML`), managed Carapace spec symlinks, cache invalidation, precedence, `doctor` diagnostics, and `uninstall` cleanup.
- [COMPLETION-PLAN.md](COMPLETION-PLAN.md) scopes three sequential implementation PRs ([DEV-85](https://linear.app/psols/issue/DEV-85)–[DEV-87](https://linear.app/psols/issue/DEV-87)). [DEV-84](https://linear.app/psols/issue/DEV-84) delivered the approved design, spec/plan updates, and Linear decomposition; the runtime came with [DEV-85](https://linear.app/psols/issue/DEV-85)–[DEV-87](https://linear.app/psols/issue/DEV-87).

**Tests**

- Baseline empirical verification against `carapace-bin 1.8.5` in temporary `HOME` directories confirmed platform specs-dir resolution, symlink traversal, and dynamic `"$(...)"` macro execution with `C_FLAG_*` / `C_VALUE` env variables.
- Documentation verification: local Markdown link checks, `git diff --check`, repo hygiene/lint checks, and independent quality review.

**Done when**

- [COMPLETION-SPEC.md](COMPLETION-SPEC.md) and [COMPLETION-PLAN.md](COMPLETION-PLAN.md) are published, [MARKSHARC-SPEC.md](MARKSHARC-SPEC.md) and this plan are updated, and [DEV-85](https://linear.app/psols/issue/DEV-85)–[DEV-87](https://linear.app/psols/issue/DEV-87) are created with dependency edges. Runtime completion parity is accepted across [DEV-85](https://linear.app/psols/issue/DEV-85)–[DEV-87](https://linear.app/psols/issue/DEV-87).

**Outcome:** Delivered in [PR #36](https://github.com/markfrommn/marksharc/pull/36) (design), [PR #39](https://github.com/markfrommn/marksharc/pull/39), [PR #40](https://github.com/markfrommn/marksharc/pull/40) and [PR #41](https://github.com/markfrommn/marksharc/pull/41). One `.comp` spec per command now renders native zsh, Bash 4.4+ and fish completions and the Carapace specs; the replaced hand-written files are gone.

##### L8 implementation boundaries (all Done)

| Entry | Issue                                           | Status | Scope                                                                                                                                                                                                                                      | Estimate | Depends on                                      |
| ----- | ----------------------------------------------- | ------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------- | ----------------------------------------------- |
| L8.1  | [DEV-85](https://linear.app/psols/issue/DEV-85) | Done ([PR #39](https://github.com/markfrommn/marksharc/pull/39)) | Offline `core/cli/complete` candidate helper, `.comp` parser, four-target renderer (`render-completions.zsh`), `render`/`envid` integration, and unit/golden/syntax tests                                                                  | 3        | [DEV-84](https://linear.app/psols/issue/DEV-84) |
| L8.2  | [DEV-86](https://linear.app/psols/issue/DEV-86) | Done ([PR #40](https://github.com/markfrommn/marksharc/pull/40)) | `.comp` specs for `marksharc`, `launch-session`, `launch-repo`, and `cwf-new`; native zsh/Bash/Fish runtime wiring (`core/bash/complete.bash`, Fish cache path); retire replaced hand-written files; cross-shell native & PTY parity tests | 3        | [DEV-85](https://linear.app/psols/issue/DEV-85) |
| L8.3  | [DEV-87](https://linear.app/psols/issue/DEV-87) | Done ([PR #41](https://github.com/markfrommn/marksharc/pull/41)) | Managed Carapace spec symlinks, cache invalidation, zsh/Bash Carapace precedence, `doctor` & `uninstall` integration, Carapace end-to-end tests, and docs                                                                                  | 3        | [DEV-86](https://linear.app/psols/issue/DEV-86) |

#### L9 — Migrate legacy history import tool and specs ([DEV-65](https://linear.app/psols/issue/DEV-65)) — Done

- **Repo:** marksharc
- **Estimate:** 2
- **Depends on:** P2.2 ([DEV-42](https://linear.app/psols/issue/DEV-42))
- **Related:** P1.3 ([DEV-36](https://linear.app/psols/issue/DEV-36))

**Goal:** Migrate `scripts/import-legacy-history.zsh` and `history_import_spec.sh` (originally delivered in `mark-desktop-files` by [DEV-36](https://linear.app/psols/issue/DEV-36) and intentionally deferred during [DEV-42](https://linear.app/psols/issue/DEV-42)) into `marksharc`.

**Scope**

- Choose the destination in `marksharc` for the legacy zsh history import executable and move its ShellSpec coverage (extended-history format, multiline entries, per-directory history trees, duplicate handling).
- Document the destination and invocation in specs/docs, keeping tests hermetic with temporary `HOME` and command stubs.

**Done when**

- The import executable and its moved specs live in `marksharc` and pass on macOS and Ubuntu.

**Outcome:** Migrated from `mark-desktop-files` (`5157f71e8c242a64e93598b44d93f9991fdcf16b`; originally introduced in `6509f68` / [DEV-36](https://linear.app/psols/issue/DEV-36) and updated in `b0b17d6`):

- **Destination:** `modules/history-atuin/bin/import-legacy-history` (executable `#!/bin/zsh -f`, automatically on `PATH` in zsh, Bash, and Fish when `history-atuin` is active and `atuin` is installed; invocable directly by path for `--dry-run` before installing `atuin`) and `modules/history-atuin/tests/history_import_spec.sh` (discovered via `tests/spec/zsh/modules/history-atuin` and registered in `tests/README.md`).
- **Portable invocation change:** Removed personal `-sol` defaults to satisfy Design Rule 10 and the portable personal-value lint. Defaults now cover `~/.zsh_history`, `~/.zhistory`, `$ZDOTDIR/.zsh_history`, and `~/.cache/zsh-directory-history`; copied host histories (e.g. `~/.zsh_history-<host>`, `~/.cache/zsh-directory-history-<host>`) are passed explicitly via `--source` and `--tree`, where `-<NAME>` suffixes still populate the host label automatically.
- **Automated verification vs. operator-only steps:** Automated ShellSpec tests run strictly against temporary `HOME` fixtures and command stubs (never touching a real Atuin database). Running the actual import on a live host (`import-legacy-history --dry-run`, then `import-legacy-history` with any copied `--source`/`--tree` arguments, followed by `atuin stats` and `history | egrep <pattern>`) remains an operator-only step; retiring the source copy in `mark-desktop-files` remains scoped to [DEV-59](https://linear.app/psols/issue/DEV-59).

## Spec coverage

| Spec section                                        | Delivered by                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| --------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 4.4 Planned abandonment                             | [DEV-34](https://linear.app/psols/issue/DEV-34), [DEV-35](https://linear.app/psols/issue/DEV-35), [DEV-36](https://linear.app/psols/issue/DEV-36) (Done); [DEV-59](https://linear.app/psols/issue/DEV-59) (Backlog)                                                                                                                                                                                                                                     |
| 6.1–6.3 Layers, repo layout, overlay                | [DEV-40](https://linear.app/psols/issue/DEV-40), [DEV-41](https://linear.app/psols/issue/DEV-41), [DEV-42](https://linear.app/psols/issue/DEV-42) (Done)                                                                                                                                                                                                                                                                                                |
| 6.4 Module contract                                 | [DEV-37](https://linear.app/psols/issue/DEV-37), [DEV-38](https://linear.app/psols/issue/DEV-38), [DEV-39](https://linear.app/psols/issue/DEV-39) (Done)                                                                                                                                                                                                                                                                                                |
| 6.5 Directive vocabulary                            | [DEV-37](https://linear.app/psols/issue/DEV-37) (metadata), [DEV-49](https://linear.app/psols/issue/DEV-49) (env, path, alias, completion), [DEV-52](https://linear.app/psols/issue/DEV-52) (package, update, installer), PSOLS-46 (doctor) (Done)                                                                                                                                                                                                                         |
| 6.6 Session classes and wiring                      | [DEV-37](https://linear.app/psols/issue/DEV-37) (zsh), [DEV-50](https://linear.app/psols/issue/DEV-50) (bash), [DEV-57](https://linear.app/psols/issue/DEV-57) (fish) (Done)                                                                                                                                                                                                                                                                            |
| 6.7 PATH composition                                | [DEV-38](https://linear.app/psols/issue/DEV-38), [DEV-49](https://linear.app/psols/issue/DEV-49) (Done)                                                                                                                                                                                                                                                                                                                                                 |
| 6.8 Plugins                                         | [DEV-35](https://linear.app/psols/issue/DEV-35) (zsh loader), [DEV-54](https://linear.app/psols/issue/DEV-54), [DEV-57](https://linear.app/psols/issue/DEV-57) (fish loader) (Done)                                                                                                                                                                                                                                                                     |
| 6.9 Completion                                      | [DEV-35](https://linear.app/psols/issue/DEV-35), [DEV-38](https://linear.app/psols/issue/DEV-38), [DEV-49](https://linear.app/psols/issue/DEV-49), [DEV-55](https://linear.app/psols/issue/DEV-55), [DEV-84](https://linear.app/psols/issue/DEV-84), [DEV-85](https://linear.app/psols/issue/DEV-85), [DEV-86](https://linear.app/psols/issue/DEV-86), [DEV-87](https://linear.app/psols/issue/DEV-87) (Done)                      |
| 6.10 Caching, reload, verbosity                     | [DEV-37](https://linear.app/psols/issue/DEV-37), [DEV-44](https://linear.app/psols/issue/DEV-44) (Done)                                                                                                                                                                                                                                                                                                                                                 |
| 6.11 Write-once commands and shims                  | [DEV-51](https://linear.app/psols/issue/DEV-51), [DEV-58](https://linear.app/psols/issue/DEV-58), [DEV-69](https://linear.app/psols/issue/DEV-69) (Done)                                                                                                                                                                                                                                                                                                |
| 6.12 History                                        | [DEV-36](https://linear.app/psols/issue/DEV-36) (Done); [DEV-65](https://linear.app/psols/issue/DEV-65) (legacy import migration, Done)                                                                                                                                                                                                                                                                                                                 |
| 6.13 Multiplexers                                   | [DEV-39](https://linear.app/psols/issue/DEV-39) (lift), [DEV-53](https://linear.app/psols/issue/DEV-53) (adapters) (Done)                                                                                                                                                                                                                                                                                                                               |
| 6.14 Sync                                           | [DEV-45](https://linear.app/psols/issue/DEV-45), [DEV-56](https://linear.app/psols/issue/DEV-56) (Done)                                                                                                                                                                                                                                                                                                                                                 |
| 6.15 Day 0 and Day 2                                | [DEV-44](https://linear.app/psols/issue/DEV-44), [DEV-71](https://linear.app/psols/issue/DEV-71), [DEV-45](https://linear.app/psols/issue/DEV-45), [DEV-52](https://linear.app/psols/issue/DEV-52), [DEV-68](https://linear.app/psols/issue/DEV-68), [DEV-63](https://linear.app/psols/issue/DEV-63), [DEV-66](https://linear.app/psols/issue/DEV-66), [DEV-67](https://linear.app/psols/issue/DEV-67) (doctor test hardening), PSOLS-45 (`homebrew` installer) (Done)          |
| 6.16 Interactive Bash; [BASH-SPEC.md](BASH-SPEC.md) | [DEV-61](https://linear.app/psols/issue/DEV-61) (design), [DEV-80](https://linear.app/psols/issue/DEV-80), [DEV-81](https://linear.app/psols/issue/DEV-81), [DEV-82](https://linear.app/psols/issue/DEV-82), [DEV-83](https://linear.app/psols/issue/DEV-83) (Done)                                                                                                                                                                                     |
| 7 Module catalog                                    | [DEV-38](https://linear.app/psols/issue/DEV-38), [DEV-39](https://linear.app/psols/issue/DEV-39), [DEV-40](https://linear.app/psols/issue/DEV-40), [DEV-54](https://linear.app/psols/issue/DEV-54), [DEV-55](https://linear.app/psols/issue/DEV-55), [DEV-72](https://linear.app/psols/issue/DEV-72), [DEV-70](https://linear.app/psols/issue/DEV-70) (pager `MANPATH`) (Done); [DEV-60](https://linear.app/psols/issue/DEV-60) (Deferred); [DEV-89](https://linear.app/psols/issue/DEV-89), [DEV-90](https://linear.app/psols/issue/DEV-90) (`git-worktree` fixes, Backlog) |
| 8 Testing and quality                               | Every PR; [DEV-41](https://linear.app/psols/issue/DEV-41) (CI), [DEV-48](https://linear.app/psols/issue/DEV-48) (inventory) (Done)                                                                                                                                                                                                                                                                                                                      |
| [LAUNCH-SPEC.md](LAUNCH-SPEC.md)                    | [DEV-78](https://linear.app/psols/issue/DEV-78) (design), [DEV-79](https://linear.app/psols/issue/DEV-79), [DEV-74](https://linear.app/psols/issue/DEV-74), [DEV-75](https://linear.app/psols/issue/DEV-75), [DEV-76](https://linear.app/psols/issue/DEV-76) (Done); per section in [LAUNCH-PLAN.md](LAUNCH-PLAN.md)                                                                                                                                    |
| [COMPLETION-SPEC.md](COMPLETION-SPEC.md)            | [DEV-84](https://linear.app/psols/issue/DEV-84) (design), [DEV-85](https://linear.app/psols/issue/DEV-85), [DEV-86](https://linear.app/psols/issue/DEV-86), [DEV-87](https://linear.app/psols/issue/DEV-87) (Done); [DEV-95](https://linear.app/psols/issue/DEV-95) (`--base-only` under dash, Backlog); per section in [COMPLETION-PLAN.md](COMPLETION-PLAN.md)                                                                                                                                                                |
| 9 Migration map                                     | [DEV-42](https://linear.app/psols/issue/DEV-42), [DEV-43](https://linear.app/psols/issue/DEV-43), [DEV-46](https://linear.app/psols/issue/DEV-46) (Done); [DEV-59](https://linear.app/psols/issue/DEV-59) (Backlog)                                                                                                                                                                                                                                     |
| 10 Design rules                                     | [DEV-47](https://linear.app/psols/issue/DEV-47) (Done)                                                                                                                                                                                                                                                                                                                                                                                               |
| 6.17 Agent instructions and AI profiles | [DEV-64](https://linear.app/psols/issue/DEV-64) (Done) |
| 4.2 Interactive Bash extension                      | [DEV-61](https://linear.app/psols/issue/DEV-61) (design), [DEV-80](https://linear.app/psols/issue/DEV-80), [DEV-81](https://linear.app/psols/issue/DEV-81), [DEV-82](https://linear.app/psols/issue/DEV-82), [DEV-83](https://linear.app/psols/issue/DEV-83) (Done)                                                                                                                                                                                     |
| 4.3 Maybe later                                     | [DEV-62](https://linear.app/psols/issue/DEV-62), [DEV-72](https://linear.app/psols/issue/DEV-72) (L6), [DEV-63](https://linear.app/psols/issue/DEV-63) (Done); [DEV-64](https://linear.app/psols/issue/DEV-64) (Done); [DEV-60](https://linear.app/psols/issue/DEV-60) (Deferred); the Go helper has no issue yet                                                                                                                                    |
