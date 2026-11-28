Describe 'repository hygiene'
  ignored() { "$REAL_GIT" -C "$MARKSHARC_ROOT" check-ignore -q --no-index -- "$1"; }

  Describe 'ignore rules'
    Parameters
      AGENTS.md
      AGENTS.override.md
      CLAUDE.md
      GEMINI.md
      KILO.md
      WARP.md
      modules/example/CLAUDE.md
      .agents/skills/example/SKILL.md
      .claude/settings.json
      .claude/hooks/example.sh
      .codex/config.toml
      .cursor/rules/example.mdc
      .omp/example
      .cwf-settings.yaml
      .cwf-ai-manifest.json
      .cwf/ai/ext/example.md
      .cwf/phase-runs/phase-1.json
      .cwft-settings.yaml
      .cwft-ai-manifest.json
      .cwft/ai/ext/example.md
      .marksharc-ai-profile
      .vscode/settings.json
      docs/COMMON-WORKFLOW.md
      memory/local/example.md
    End
    It "ignores agent configuration: $1"
      When call ignored "$1"
      The status should be success
    End
  End

  It 'keeps the shared memory index tracked'
    When call ignored memory/MEMORY.md
    The status should be failure
  End

  It 'keeps the generic agent guide tracked'
    When call ignored ai/AGENTS.md
    The status should be failure
  End

  # root_links: the index holds both root paths as links to ai/AGENTS.md (spec 6.17).
  root_links() {
    for name in AGENTS.md CLAUDE.md; do
      entry=$("$REAL_GIT" -C "$MARKSHARC_ROOT" ls-files -s -- "$name")
      case $entry in 120000\ *) ;; *) echo "$name: $entry"; return 1 ;; esac
      target=$("$REAL_GIT" -C "$MARKSHARC_ROOT" cat-file -p ":$name")
      [ "$target" = ai/AGENTS.md ] || { echo "$name -> $target"; return 1; }
    done
  }
  It 'tracks the root AGENTS.md and CLAUDE.md as links to ai/AGENTS.md'
    When call root_links
    The status should be success
  End

  # Apart from the two root links and the generic guide, no agent configuration is tracked.
  tracked_agent_config() {
    "$REAL_GIT" -C "$MARKSHARC_ROOT" ls-files |
      grep -E '(^|/)(AGENTS|AGENTS\.override|CLAUDE|GEMINI|KILO|WARP)\.md$|^\.(agents|claude|codex|cursor|omp|vscode)/|^\.cwf|^\.marksharc-ai-profile$|^docs/COMMON-WORKFLOW\.md$' |
      grep -v -x -e AGENTS.md -e CLAUDE.md -e ai/AGENTS.md || :
  }
  It 'tracks no other agent configuration'
    When call tracked_agent_config
    The output should equal ''
  End

  guide_current() {
    cd "$MARKSHARC_ROOT" && PATH="${REAL_GIT%/*}:$PATH" "$MARKSHARC_ROOT/bin/marksharc" ai render --check
  }
  It 'keeps ai/AGENTS.md current with its template and slots'
    When run guide_current
    The status should be success
    The error should equal ''
  End
End
