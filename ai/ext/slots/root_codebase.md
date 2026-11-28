- `bin/marksharc` dispatches to one executable per subcommand in `core/cli/`.
- `core/zsh/`, `core/bash/` and `core/fish/` are the shell cores: startup phases, the module
  loader, rendering and caches.
- `modules/<name>/` is a public module: a declarative `module.conf`, plus optional native
  `init.<shell>` files, `functions/`, `bin/`, `completions/` and `tests/`.
- `templates/overlay/` is the skeleton of a user's overlay.
- `tests/` holds the ShellSpec suites (`spec/`), the fishtape units (`fish/`), lint and
  support tools.
- `ai/` holds this guidance: the guide template, the guidance slots and the workflow-tool
  settings (spec 6.17).

The `marksharc` command and the write-once executables are zsh programs. Environment, PATH and
aliases are declared once in `module.conf` and rendered for every shell. Interactive behaviour
is written natively for each shell, never ported from another. A module never assumes that
another module or an optional tool is present.

Read `docs/ARCHITECTURE.md` before changing `core/`, `docs/MODULE-AUTHORING.md` before
changing a module, and `tests/README.md` before writing tests.
