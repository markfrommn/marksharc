There is no build step. Run commands from the repository root.

- `tests/check` runs lint and every suite in CI order. Run it before sharing work.
- `tests/run-tests --shell zsh spec/zsh/<name>_spec.sh` runs one spec file. The `spec/contract`,
  `spec/install` and `spec/repo` suites take `--shell sh`.
- `tests/lint` runs the static checks alone, and `tests/run-fish-units` the fishtape units.
- `tests/support/gen-module-reference` and `marksharc ai render` regenerate the generated files.

ShellSpec must match `tests/shellspec.pin`; otherwise set `SHELLSPEC_BIN` to a pinned checkout.
CI runs on macOS and Ubuntu, so a command must work with the BSD and the GNU userland.
`tests/README.md` has the detail.
