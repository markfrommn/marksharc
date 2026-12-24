# Developing marksharc

Start here if you want to change marksharc or add a module. The pages below go deeper; read the
one your task needs.

| Page | Read it when |
| --- | --- |
| [ARCHITECTURE.md](ARCHITECTURE.md) | You are changing the core, or need to know what happens at startup, render or reload |
| [MODULE-AUTHORING.md](MODULE-AUTHORING.md) | You are writing or changing a module |
| [CONFIGURATION.md](CONFIGURATION.md) | You need the directive format that `module.conf` and the overlay share |
| [DESIGN-RULES.md](DESIGN-RULES.md) | You want the reasoning behind a rule, or think you need an exception |
| [tests/README.md](../tests/README.md) | You are writing or running tests |
| [write-once.md](write-once.md) | Your command must change the shell that calls it |
| [completions.md](completions.md) | You are adding a completion |
| [MUX-ADAPTERS.md](MUX-ADAPTERS.md) | You are adding a multiplexer |
| [fish.md](fish.md) | You are writing fish module code |

The [specification](../specs/MARKSHARC-SPEC.md) is the contract. When a page here disagrees
with it, the specification is right and the page needs a fix.

## Tools

| Tool | Version | Used for |
| --- | --- | --- |
| zsh | 5.9+ | Core and CLI; the zsh suite |
| fish | 4.x | Fish loader and cross-shell contracts, `fish --no-execute` and `fish_indent --check` |
| bash | 5.x | Environment parity and contract suite |
| ShellSpec | 0.28.1, pinned in `tests/shellspec.pin` | All specs |
| shellcheck | current | Lint for `sh` and `bash` files |
| git, python3 | any recent | Fixtures |

On macOS: `brew install fish shellcheck shellspec`, then check that
`shellspec --version` prints the pinned version. Elsewhere, or for an exact
pin, check out the commit in `tests/shellspec.pin` and point
`SHELLSPEC_BIN` at its `shellspec` script, as CI does.

## Checks

```sh
tests/check
```

This runs `tests/lint` and every suite, in the same order as CI (including the
contract-inventory check in `tests/spec/repo/inventory_spec.sh`). See
[tests/README.md](../tests/README.md) for single suites, the contract inventory
and the test rules. Run `tests/bench-startup` for an advisory batch and PTY
interactive startup-time check in a throwaway HOME.
CI runs on `macos-latest` and `ubuntu-latest` for every pull request and every
push to `main`; both must be green before a merge.

## Documentation

`docs/MODULES.md` is generated. After adding, removing or changing a module, regenerate it:

```sh
tests/support/gen-module-reference
```

`tests/spec/repo/docs_spec.sh` fails when that page is out of date, and when a relative link
in `README.md`, `docs/` or `specs/` points at a file or heading that does not exist. It runs in
`tests/check`. The main CI workflow skips Markdown-only changes, so a separate `Docs` workflow
runs this one spec for them.

To check that the README alone is enough to install on a clean machine:

```sh
tests/e2e/readme-container.sh                        # this working tree, in a fresh container
tests/e2e/readme-container.sh --source github-clone  # the README's commands as published
```

It needs Docker and is not part of CI.

Write user-facing pages for someone who has never seen marksharc. Keep examples free of
personal values, as in code. The issue tracker is private, so do not link to it from `README.md`
or `docs/`; cite an issue key as plain text where it helps.

## Measuring a live shell

The test suites run in a temporary HOME. To time a real host's startup, or to
try a tool against it, use a live shell. Three things make a measurement from
inside an agent or a script go wrong:

- **Agent markers change the session class.** A shell started from an agent
  inherits markers such as `CLAUDECODE`, so it runs as `agent` and skips the
  init phase (spec 6.6). Unset every variable in the `agent.markers` option
  first.
- **`interactive` needs a terminal on stdin and stdout.** Redirecting stdout
  to `/dev/null` or a file makes the shell `batch`. Run it under a
  pseudo-terminal and send its output to `/dev/tty`, and write the results to
  a file instead:

  ```sh
  # Linux; on macOS: script -q /dev/null zsh -f bench.zsh
  script -qec 'zsh -f bench.zsh' /dev/null
  ```

  Inside `bench.zsh`, start each shell as
  `zsh -i -c exit </dev/tty >/dev/tty`, time it with `$EPOCHREALTIME`, and
  set `MARKSHARC_ENV=` so every run rebuilds the environment. Confirm the
  class once with `echo $MARKSHARC_SESSION`.
- **Trials must not touch the real overlay or cache.** Point `MARKSHARC_CONFIG`
  at a scratch overlay and `XDG_CACHE_HOME` at a scratch cache. The scratch
  overlay links every entry of the real one except `config.conf`, which is a
  copy you can change, for example with `module node-nvm off`. Give the tool
  under trial scratch directories of its own as well.

`MARKSHARC_VERBOSE=1` prints each module's env and init time.
`specs/archive/DEV-62-PLAN.md` gives an example of the method and its results.

## Rules

- Every behaviour change ships with a spec. Specs use a temporary HOME and
  command stubs, never real services.
- Portable code (`core/`, `modules/`, `templates/`) holds no personal values:
  no user, host, org or site names, and no home paths.
- Shell startup makes no installs or pulls. Eligible interactive shells may start the
  detached, throttled notify fetch and print a cached behind notice; batch and agent
  startup stays quiet and offline. Tests disable notify unless explicitly exercising it.
- The framework checkout is never written at run time.
- No rendered agent configuration is committed. The root `AGENTS.md` and
  `CLAUDE.md` are tracked only as links to `ai/AGENTS.md`. `.gitignore` keeps
  rendered root files, `.claude/`, `.agents/`, `.omp/`, `.codex/`, `.cursor/`,
  `.vscode/`, `.cwf*` and `docs/COMMON-WORKFLOW.md` out, and
  `tests/spec/repo/hygiene_spec.sh` checks it. Keep the agent block last in
  `.gitignore`. See [Agent instructions and workflow profiles](#agent-instructions-and-workflow-profiles).

[DESIGN-RULES.md](DESIGN-RULES.md) explains the fourteen design rules; section 10 of
[the specification](../specs/MARKSHARC-SPEC.md) states them.

## Branches, commits and pull requests

- One pull request per Linear issue. Name the branch after the issue, such as
  `<user>/dev-41-<slug>`.
- Use Conventional Commit subjects (`feat:`, `fix:`, `test:`, `docs:`, `chore:`, `ci:`).
- Add a line to `CHANGELOG.md` under `Unreleased` for user-visible changes.

## Agent instructions and workflow profiles

`ai/AGENTS.md` is the guide for AI coding agents. The root `AGENTS.md` and `CLAUDE.md` are
links to it, so an agent that opens a fresh clone finds it with no setup. Section 6.17 of
[the specification](../specs/MARKSHARC-SPEC.md) is the contract for everything in this section.

| File | What it is |
| --- | --- |
| `ai/ext/slots/root_*.md` | The repository's own guidance: overview, authority notes, rules, code base and toolchain. Edit these. |
| `ai/AGENTS.md.template` | The guide's skeleton. A `<!-- slot: NAME -->` line pulls in one slot. |
| `ai/AGENTS.md` | Generated. Do not edit it. |
| `ai/cwf-settings.yaml` | Settings for a rendered workflow profile. |

After you change a slot or the template, regenerate the guide and commit the result:

```sh
marksharc ai render
```

`tests/spec/repo/hygiene_spec.sh` fails when `ai/AGENTS.md` is stale.

Keep the slots short and free of `{{`. The workflow tool renders the same slots into several
root files, and it warns when one of them passes 16384 bytes; the largest is close to that
today. Move reference material to a page under `docs/` and leave a one-line pointer.

### Switching to a workflow profile

The `cwf` workflow tool can replace the generic guide with a rendered profile: agent
definitions, skills and a workflow guide for several agent harnesses. If you use it, switch a
work tree with one command:

```sh
marksharc ai profile cwf          # the phase-lite workflow
marksharc ai profile cwf full     # the full phase workflow
marksharc ai profile cwft         # the same, rendered by cwft
marksharc ai profile generic      # back to the committed state
marksharc ai profile              # print the active profile
```

Run it anywhere inside the work tree you want to change. Use that work tree's own
`bin/marksharc` when your installed copy is older than the change you are working on.

A rendered profile writes `AGENTS.md`, `CLAUDE.md`, `AGENTS.override.md` and similar root files,
the agent directories (`.claude/`, `.agents/`, `.codex/`, `.omp/`, `.vscode/`) and
`docs/COMMON-WORKFLOW.md`. The
command also writes an ignored copy of the settings and of `ai/ext/` at the root, for the tool to
read. None of this is committed, and git does not see the switch:

- The last block of `.gitignore` ignores everything a profile writes.
- The two root links are tracked. While a profile is active the command sets git's skip-worktree
  bit on them, so `git status`, `git add -A` and `git add -u` ignore the files that replaced
  them, and a commit still carries the links. `git ls-files -v AGENTS.md CLAUDE.md` shows `S`
  while the bit is set.
- The tool rewrites its own block in `.gitignore`. The command puts the file back as it was.

Check a switch with `git status --short`, which prints nothing, and with `cwf ai status`.

Things to know:

- A new work tree starts in the generic profile. `cwf ai install` refuses to run there, because
  the root links are not its own files. Use `marksharc ai profile cwf`.
- To change the settings or the guidance of an active profile, edit `ai/cwf-settings.yaml` or
  `ai/ext/` and run the profile command again. It overwrites its copies at the root.
- The command never overwrites a `.cwf-settings.yaml` or `.cwf/ai/ext/` that it did not write.
  Move a hand-written one away, then switch.
- If a pull or a branch switch changes the root links themselves while a profile is active, git
  stops and names them. Run `marksharc ai profile generic`, repeat the git command, and switch
  back.
- `cwft` has not caught up with `cwf`. Version 0.2.0 rejects the settings source, and the command
  then returns to the generic profile. The `cwft` path is covered by stub tests only.

Memory notes live in `memory/`. With a `cwf` profile active, `cwf ai memory new` writes one and
`cwf ai memory index` rebuilds `memory/MEMORY.md`. `memory/local/` is ignored.
