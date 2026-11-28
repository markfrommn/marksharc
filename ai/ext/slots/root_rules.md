1. Every behaviour change ships with a test in the same change: a ShellSpec example, or a
   fishtape unit for a native fish function. The suites are the only proof that three shells agree.
2. Tests use a temporary HOME and command stubs. They never install anything or call a real
   service, because they run on developer machines and in CI.
3. Portable code (`core/`, `modules/`, `templates/`) holds no personal values: no user, host,
   organisation or site name and no home path. These come from the user's overlay.
4. Shell startup is quiet, fast and offline: no installs, and no fetches except the detached
   notify fetch (spec 6.14). Agents and scripts depend on the silence.
5. The framework checkout is never written at run time, so an update is always a fast-forward.
   Configuration goes in the overlay; derived state goes in the cache and state directories.
6. Data stays data. Preserve spaces and metacharacters, and never evaluate generated or
   user-supplied text as shell code, except a tool's own documented shell integration.
7. Fail before destructive work: validate first, confirm, and let the tool that owns a file
   delete it.
8. A missing optional tool or directory never breaks startup.
9. Generated files are not edited by hand: `docs/MODULES.md` comes from
   `tests/support/gen-module-reference` and `ai/AGENTS.md` from `marksharc ai render`. A
   repository spec fails when either is stale.
10. No rendered agent configuration is committed. The root `AGENTS.md` and `CLAUDE.md` are
    tracked only as links to `ai/AGENTS.md` (spec 6.17).
11. One pull request per issue, on a branch named after it, with Conventional Commit subjects and
    a line under `Unreleased` in `CHANGELOG.md` for a user-visible change.
12. `README.md` and `docs/` never link to the private issue tracker. Cite an issue key as
    plain text.

`docs/DESIGN-RULES.md` explains the design rules and names the check behind each one.
