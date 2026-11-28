# marksharc ai (spec 6.17): the generic agent guide renderer and the cwf and cwft profile
# switch. Every example works in a disposable git repository whose path holds a space, with stub
# cwf and cwft commands modelled on cwf 0.22.0: install refuses while a root link path exists,
# writes regular root files, agent directories, a manifest and an edit to .gitignore; remove
# deletes the render and the manifest and leaves the settings file and .cwf/ alone.
Describe 'marksharc ai'
  # ai_stubs: cwf and cwft stubs, and git on PATH for the command.
  ai_stubs() {
    local body
    body=$(cat <<'EOF'
t=${0##*/}
printf '%s %s\n' "$t" "$*" >> "$OPLOG"
case "$*" in
  'ai install --force')
    for f in AGENTS.md CLAUDE.md; do
      if [ -e "$f" ] || [ -L "$f" ]; then
        printf '%s saw %s\n' "$t" "$f" >> "$OPLOG"
        printf '%s: %s exists and was not rendered by %s\n' "$t" "$f" "$t" >&2
        exit 3
      fi
    done
    [ -f ".$t-settings.yaml" ] && cp ".$t-settings.yaml" "$TEST_ROOT/seen-settings"
    [ -f ".$t/ai/ext/module.yaml" ] && printf '%s saw ext\n' "$t" >> "$OPLOG"
    mkdir -p .claude docs
    printf 'rendered by %s\n' "$t" > AGENTS.md
    printf 'rendered by %s\n' "$t" > CLAUDE.md
    if [ -n "${STUB_INSTALL_FAIL_EARLY:-}" ]; then
      printf '\n#BEGIN %s-ai partial\n' "$t" >> .gitignore
      exit 4
    fi
    printf 'override by %s\n' "$t" > AGENTS.override.md
    printf '{}\n' > .claude/settings.json
    printf 'workflow\n' > docs/COMMON-WORKFLOW.md
    printf '\n#BEGIN %s-ai\n.%s/phase-runs/\n#END %s-ai\n' "$t" "$t" "$t" >> .gitignore
    cp .gitignore "$TEST_ROOT/gitignore-at-install"
    printf '{"tool": "%s", "files": [{"path": "AGENTS.md"}, {"path":"CLAUDE.md"}, {"path": "AGENTS.override.md"}]}\n' "$t" > ".$t-ai-manifest.json"
    if [ -n "${STUB_INTERRUPT:-}" ]; then
      printf '\n#BEGIN %s-ai interrupted\n' "$t" >> .gitignore
      p=$PPID
      while [ "${p:-1}" -gt 1 ]; do
        case $(ps -o args= -p "$p") in *core/cli/ai*) kill -TERM "$p" ;; esac
        p=$(ps -o ppid= -p "$p" | tr -d ' ')
      done
      exit 0
    fi
    [ -n "${STUB_STRAY:-}" ] && printf 'stray\n' > stray.txt
    [ -n "${STUB_INSTALL_FAIL:-}" ] && exit 4
    echo "$t: installed"
    exit 0
    ;;
  'ai remove --force')
    [ -n "${STUB_REMOVE_FAIL:-}" ] && exit 5
    rm -rf AGENTS.md CLAUDE.md AGENTS.override.md .claude docs/COMMON-WORKFLOW.md ".$t-ai-manifest.json"
    printf '\n#BEGIN %s-ai\n#END %s-ai\n' "$t" "$t" >> .gitignore
    exit 0
    ;;
esac
exit 9
EOF
)
    stub_command cwf "$body"
    stub_command cwft "$body"
    stub_command git "exec '$REAL_GIT' \"\$@\""
  }

  # ai_repo: a committed repository in the generic profile at $repo.
  ai_repo() {
    emulate -L zsh
    ai_stubs
    repo="$TEST_ROOT/my repo"
    mkdir -p "$repo/ai/ext/slots" "$repo/src" "$repo/docs"
    cd "$repo" || return 1
    "$REAL_GIT" init -q -b main
    "$REAL_GIT" config user.email fixture@example.invalid
    "$REAL_GIT" config user.name Fixture
    { print -r -- 'node_modules/'; print; sed -n '/^# Rendered agent configuration/,$p' "$MARKSHARC_ROOT/.gitignore"; print; } > .gitignore
    print -r -- '# Guide' > ai/AGENTS.md.template
    print -r -- '' >> ai/AGENTS.md.template
    print -r -- '<!-- slot: root_overview -->' >> ai/AGENTS.md.template
    print -r -- 'Overview text.' > ai/ext/slots/root_overview.md
    print -r -- 'id: ext/example' > ai/ext/module.yaml
    printf '# Guide\n\nOverview text.\n' > ai/AGENTS.md
    cat > ai/cwf-settings.yaml <<'EOF'
repo_version: 2
ai:
  profile:
    - preset/generic-lite # variant: lite
    - preset/generic # variant: full
    - cap/gha
  values:
    #homebrew_org: example
    repo_display: example
EOF
    print -r -- one > src/file.txt
    print -r -- docs > docs/README.md
    ln -s ai/AGENTS.md AGENTS.md
    ln -s ai/AGENTS.md CLAUDE.md
    "$REAL_GIT" add -A
    "$REAL_GIT" add -f AGENTS.md CLAUDE.md
    "$REAL_GIT" commit -qm initial
    : > "$OPLOG"
  }
  g() { "$REAL_GIT" -C "$repo" "$@"; }
  # ai ARGS...: run the command from ${AI_CWD:-$repo}; output in $TEST_ROOT/out and err.
  ai() {
    ( cd "${AI_CWD:-$repo}" && "$MARKSHARC_ROOT/bin/marksharc" ai "$@" ) > "$TEST_ROOT/out" 2> "$TEST_ROOT/err"
  }
  show() { cat "$TEST_ROOT/out" "$TEST_ROOT/err" "$OPLOG"; }
  # clean: git status and both add dry-runs are empty.
  clean() {
    local s a u
    s=$(g status --porcelain) a=$(g add -A -n) u=$(g add -u -n)
    [[ -z $s && -z $a && -z $u ]] || { print -r -- "status: $s" "add -A: $a" "add -u: $u"; return 1; }
  }
  # snap: every file, link and directory with its content, the index flags and git status.
  snap() {
    ( cd "$repo" &&
      find . -path ./.git -prune -o -type f -exec cksum {} + -o -type l -exec sh -c 'for l; do printf "%s -> %s\n" "$l" "$(readlink "$l")"; done' sh {} + -o -type d -print | LC_ALL=C sort
      "$REAL_GIT" ls-files -v
      "$REAL_GIT" status --porcelain )
  }
  # links_ok: both root paths are links to ai/AGENTS.md with the skip-worktree bit clear.
  links_ok() {
    local n
    for n in AGENTS.md CLAUDE.md; do
      [[ -L $repo/$n && $(readlink "$repo/$n") == ai/AGENTS.md ]] || { print -r -- "$n is not the link"; return 1; }
      [[ $(g ls-files -v -- "$n") == "H $n" ]] || { g ls-files -v -- "$n"; return 1; }
    done
  }
  tools_called() { grep -E '^cwft? ai ' "$OPLOG"; }

  generic_to_cwf_case() {
    emulate -L zsh
    ai_repo
    ai profile cwf || { show; return 1; }
    [[ $(<"$TEST_ROOT/out") == *'marksharc: ai profile cwf lite' ]] || { show; return 2; }
    [[ $(<"$OPLOG") == $'cwf ai install --force\ncwf saw ext' ]] || { show; return 3; }
    [[ $(<"$repo/AGENTS.md") == 'rendered by cwf' && ! -L $repo/AGENTS.md && $(<"$repo/CLAUDE.md") == 'rendered by cwf' ]] || return 4
    clean || return 5
    [[ $(g ls-files -v -- AGENTS.md CLAUDE.md) == $'S AGENTS.md\nS CLAUDE.md' ]] || { g ls-files -v; return 6; }
    local settings=$(<"$repo/.cwf-settings.yaml")
    [[ $settings == *'- preset/generic-lite # variant: lite'* && $settings != *'preset/generic # variant: full'* && $settings == *'#homebrew_org: example'* ]] || { print -r -- "$settings"; return 7; }
    cmp -s "$repo/.cwf-settings.yaml" "$TEST_ROOT/seen-settings" || return 8
    diff -r "$repo/ai/ext" "$repo/.cwf/ai/ext" || return 9
    [[ $(<"$repo/.marksharc-ai-profile") == 'cwf lite' ]] || return 10
    ai profile || return 11
    [[ $(<"$TEST_ROOT/out") == 'cwf lite' ]] || { show; return 12; }
    [[ ! -s $TEST_ROOT/err ]] || { show; return 13; }
  }
  It 'switches from generic to cwf: links removed before install, the bit set, the lite settings and the extension copied, git status empty'
    When run generic_to_cwf_case
    The status should be success
  End

  cwf_full_case() {
    emulate -L zsh
    ai_repo
    ai profile cwf full || { show; return 1; }
    local settings=$(<"$repo/.cwf-settings.yaml")
    [[ $settings == *'- preset/generic # variant: full'* && $settings != *generic-lite* ]] || { print -r -- "$settings"; return 2; }
    [[ $(<"$repo/.marksharc-ai-profile") == 'cwf full' ]] || return 3
    clean || return 4
    # Naming the tool again re-renders: the old render goes first.
    : > "$OPLOG"
    ai profile cwf || { show; return 5; }
    [[ $(tools_called) == $'cwf ai remove --force\ncwf ai install --force' ]] || { show; return 6; }
    [[ $(<"$repo/.marksharc-ai-profile") == 'cwf lite' && $(<"$repo/.cwf-settings.yaml") == *generic-lite* ]] || return 7
    clean
  }
  It 'renders the full variant and re-renders when the same tool is named again'
    When run cwf_full_case
    The status should be success
  End

  cwf_to_cwft_case() {
    emulate -L zsh
    ai_repo
    ai profile cwf || { show; return 1; }
    : > "$OPLOG"
    ai profile cwft full || { show; return 2; }
    [[ $(tools_called) == $'cwf ai remove --force\ncwft ai install --force' ]] || { show; return 3; }
    [[ ! -e $repo/.cwf-settings.yaml && ! -e $repo/.cwf && ! -e $repo/.cwf-ai-manifest.json ]] || return 4
    [[ -f $repo/.cwft-settings.yaml && -f $repo/.cwft/ai/ext/module.yaml && -f $repo/.cwft-ai-manifest.json ]] || return 5
    [[ $(<"$repo/AGENTS.md") == 'rendered by cwft' && $(<"$repo/.marksharc-ai-profile") == 'cwft full' ]] || return 6
    [[ $(g ls-files -v -- AGENTS.md CLAUDE.md) == $'S AGENTS.md\nS CLAUDE.md' ]] || return 7
    clean
  }
  It 'switches from cwf to cwft through generic'
    When run cwf_to_cwft_case
    The status should be success
  End

  to_generic_case() {
    emulate -L zsh
    ai_repo
    ai profile cwf || { show; return 1; }
    mkdir -p "$repo/.cwf/phase-runs"
    print -r -- '{}' > "$repo/.cwf/phase-runs/run.json"
    : > "$OPLOG"
    ai profile generic || { show; return 2; }
    [[ $(<"$TEST_ROOT/out") == 'marksharc: ai profile generic' && ! -s $TEST_ROOT/err ]] || { show; return 3; }
    [[ $(tools_called) == 'cwf ai remove --force' ]] || { show; return 4; }
    links_ok || return 5
    local p
    for p in AGENTS.override.md .claude docs/COMMON-WORKFLOW.md .cwf-settings.yaml .cwf/ai .cwf-ai-manifest.json .marksharc-ai-profile; do
      [[ ! -e $repo/$p ]] || { print -r -- "left: $p"; return 6; }
    done
    # .cwf holds a file the command did not write, so it stays.
    [[ -f $repo/.cwf/phase-runs/run.json ]] || return 7
    clean || return 8
    ai profile || return 9
    [[ $(<"$TEST_ROOT/out") == generic ]] || return 10
    # With nothing else in it, the tool directory goes too.
    ai profile cwft || return 11
    ai profile generic || return 12
    [[ ! -e $repo/.cwft ]] || return 13
    clean
  }
  It 'returns to generic: links restored, the bit cleared, the render and the copies removed, other files kept'
    When run to_generic_case
    The status should be success
  End

  gitignore_case() {
    emulate -L zsh
    ai_repo
    cp "$repo/.gitignore" "$TEST_ROOT/gitignore-before"
    ai profile cwf full || { show; return 1; }
    # The stub did rewrite it, and the command put the same bytes back.
    ! cmp -s "$TEST_ROOT/gitignore-at-install" "$TEST_ROOT/gitignore-before" || return 2
    cmp "$repo/.gitignore" "$TEST_ROOT/gitignore-before" || return 3
    ai profile generic || { show; return 4; }
    cmp "$repo/.gitignore" "$TEST_ROOT/gitignore-before" || return 5
    clean
  }
  It 'restores .gitignore byte for byte on the switch and on the return'
    When run gitignore_case
    The status should be success
  End

  args_case() {
    emulate -L zsh
    ai_repo
    local before=$(snap)
    ai profile cwf nosuch; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'variant nosuch'*'declared: lite, full'* ]] || { show; return 1; }
    ai profile cwf Bad_Name; [[ $? == 2 && $(<"$TEST_ROOT/err") == *'invalid variant name'*Usage:* ]] || { show; return 2; }
    ai profile bogus; [[ $? == 2 && $(<"$TEST_ROOT/err") == *'unknown profile: bogus'* ]] || { show; return 3; }
    ai profile cwf lite extra; [[ $? == 2 ]] || { show; return 4; }
    ai profile generic lite; [[ $? == 2 ]] || { show; return 5; }
    ai; [[ $? == 2 && $(<"$TEST_ROOT/err") == *Usage:* ]] || { show; return 6; }
    ai bogus; [[ $? == 2 ]] || { show; return 7; }
    ai render --bogus; [[ $? == 2 ]] || { show; return 8; }
    ai render --check extra; [[ $? == 2 ]] || { show; return 9; }
    [[ ! -s $OPLOG ]] || { show; return 10; }
    [[ $(snap) == "$before" ]] || return 11
    # A settings source without variants is copied as it is, unless a variant is named.
    print -r -- 'repo_version: 2' > "$repo/ai/cwf-settings.yaml"
    g commit -qam 'no variants'
    ai profile cwf lite; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'declares no variants'* ]] || { show; return 12; }
    ai profile cwf || { show; return 13; }
    cmp "$repo/ai/cwf-settings.yaml" "$repo/.cwf-settings.yaml" || return 14
    clean
  }
  It 'rejects unknown variants with 1 and bad arguments with 2, changing nothing'
    When run args_case
    The status should be success
  End

  missing_tool_case() {
    emulate -L zsh
    ai_repo
    rm "$TEST_ROOT/bin/cwft"
    local before=$(snap)
    ai profile cwft; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'cwft is not on PATH'* ]] || { show; return 1; }
    [[ $(snap) == "$before" && ! -s $OPLOG ]] || return 2
    # A render whose tool is missing cannot be removed, so nothing starts.
    ai profile cwf || { show; return 3; }
    rm "$TEST_ROOT/bin/cwf"
    stub_command cwft 'printf "%s\n" "cwft $*" >> "$OPLOG"; exit 0'
    before=$(snap)
    : > "$OPLOG"
    ai profile cwft; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'cwf is not on PATH'* ]] || { show; return 4; }
    ai profile generic; [[ $? == 1 ]] || { show; return 5; }
    [[ $(snap) == "$before" && ! -s $OPLOG ]] || return 6
  }
  It 'fails before any change when the requested tool or the owner of the render is not on PATH'
    When run missing_tool_case
    The status should be success
  End

  install_failure_case() {
    emulate -L zsh
    ai_repo
    cp "$repo/.gitignore" "$TEST_ROOT/gitignore-before"
    STUB_INSTALL_FAIL=1 ai profile cwf; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'install --force'*'returned to generic'* ]] || { show; return 1; }
    [[ $(tools_called) == $'cwf ai install --force\ncwf ai remove --force' ]] || { show; return 2; }
    links_ok || return 3
    [[ ! -e $repo/.cwf && ! -e $repo/.cwf-settings.yaml && ! -e $repo/.marksharc-ai-profile && ! -e $repo/AGENTS.override.md ]] || return 4
    cmp "$repo/.gitignore" "$TEST_ROOT/gitignore-before" || return 5
    clean || return 6
    # A failing remove stops the switch with status 1.
    ai profile cwf || { show; return 7; }
    STUB_REMOVE_FAIL=1 ai profile generic; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'remove --force'* ]] || { show; return 8; }
    [[ $(<"$repo/.marksharc-ai-profile") == 'cwf lite' ]] || return 9
  }
  It 'returns to generic and exits 1 when the install fails'
    When run install_failure_case
    The status should be success
  End

  foreign_case() {
    emulate -L zsh
    ai_repo
    print -r -- mine > "$repo/.cwf-settings.yaml"
    local before=$(snap)
    ai profile cwf; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'.cwf-settings.yaml was not written by marksharc ai profile'*'move or delete it'* ]] || { show; return 1; }
    [[ $(snap) == "$before" && ! -s $OPLOG && $(<"$repo/.cwf-settings.yaml") == mine ]] || return 2
    # Another tool's files are not in the way.
    ai profile cwft || { show; return 3; }
    ai profile generic || { show; return 4; }
    [[ $(<"$repo/.cwf-settings.yaml") == mine ]] || return 5
    rm "$repo/.cwf-settings.yaml"
    mkdir -p "$repo/.cwf/ai/ext"
    print -r -- mine > "$repo/.cwf/ai/ext/module.yaml"
    before=$(snap)
    : > "$OPLOG"
    ai profile cwf; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'.cwf/ai/ext was not written'* ]] || { show; return 6; }
    [[ $(snap) == "$before" && ! -s $OPLOG ]] || return 7
    rm -rf "$repo/.cwf"
    # A regular root file that no render owns.
    rm "$repo/AGENTS.md"
    print -r -- mine > "$repo/AGENTS.md"
    before=$(snap)
    ai profile cwf; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'AGENTS.md is not a link'* ]] || { show; return 8; }
    ai profile generic; [[ $? == 1 ]] || { show; return 9; }
    [[ $(snap) == "$before" && ! -s $OPLOG ]] || return 10
  }
  It 'refuses to replace a settings file, an extension copy or a root file that it did not write'
    When run foreign_case
    The status should be success
  End

  unmanaged_case() {
    emulate -L zsh
    ai_repo
    # The hand-rendered state: cwf run directly, with a hand-written settings file.
    print -r -- mine > "$repo/.cwf-settings.yaml"
    rm "$repo/AGENTS.md" "$repo/CLAUDE.md"
    ( cd "$repo" && cwf ai install --force ) > /dev/null || return 1
    g checkout -- .gitignore
    ai profile || return 2
    [[ $(<"$TEST_ROOT/out") == 'cwf unmanaged' ]] || { show; return 3; }
    : > "$OPLOG"
    ai profile generic || { show; return 4; }
    [[ $(tools_called) == 'cwf ai remove --force' ]] || { show; return 5; }
    links_ok || return 6
    [[ $(<"$repo/.cwf-settings.yaml") == mine && ! -e $repo/.cwf-ai-manifest.json ]] || return 7
    clean
  }
  It 'reports and removes a render it did not make, leaving a hand-written settings file alone'
    When run unmanaged_case
    The status should be success
  End

  generic_noop_case() {
    emulate -L zsh
    ai_repo
    local before=$(snap)
    ai profile generic || { show; return 1; }
    [[ $(<"$TEST_ROOT/out") == 'marksharc: ai profile generic' && ! -s $TEST_ROOT/err && ! -s $OPLOG ]] || { show; return 2; }
    [[ $(snap) == "$before" ]] || return 3
    # From a subdirectory the command acts on the work tree's root.
    AI_CWD=$repo/src ai profile || return 4
    [[ $(<"$TEST_ROOT/out") == generic ]] || return 5
    AI_CWD=$repo/src ai profile cwf || { show; return 6; }
    [[ $(<"$repo/AGENTS.md") == 'rendered by cwf' && -f $repo/.cwf-settings.yaml && ! -e $repo/src/.cwf-settings.yaml ]] || return 7
    AI_CWD=$repo/src ai profile generic || return 8
    links_ok || return 9
    clean
  }
  It 'is a quiet success on a generic tree and works from a subdirectory'
    When run generic_noop_case
    The status should be success
  End

  repair_and_warn_case() {
    emulate -L zsh
    ai_repo
    # A root link that points elsewhere is replaced with the right one.
    rm "$repo/CLAUDE.md"
    ln -s elsewhere "$repo/CLAUDE.md"
    ai profile generic || { show; return 1; }
    links_ok || return 2
    [[ ! -s $OPLOG ]] || return 3
    clean || return 4
    # A file the tool leaves outside the ignore rules is reported, and the switch still succeeds.
    STUB_STRAY=1 ai profile cwf || { show; return 5; }
    [[ $(<"$TEST_ROOT/err") == *'warning: git status'*'?? stray.txt'* ]] || { show; return 6; }
  }
  It 'repairs a wrong root link and warns about new git status entries'
    When run repair_and_warn_case
    The status should be success
  End

  not_managed_case() {
    emulate -L zsh
    ai_stubs
    mkdir -p "$TEST_ROOT/plain"
    AI_CWD=$TEST_ROOT/plain ai profile; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'not inside a git work tree'* ]] || { show; return 1; }
    AI_CWD=$TEST_ROOT/plain ai render --check; [[ $? == 1 ]] || { show; return 2; }
    "$REAL_GIT" init -q "$TEST_ROOT/other"
    AI_CWD=$TEST_ROOT/other ai profile cwf; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'has no ai/AGENTS.md'* ]] || { show; return 3; }
    AI_CWD=$TEST_ROOT/other ai render; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'has no ai/AGENTS.md.template'* ]] || { show; return 4; }
    [[ ! -s $OPLOG ]]
  }
  It 'exits 1 outside a git work tree and in a repository without ai/AGENTS.md'
    When run not_managed_case
    The status should be success
  End

  commit_case() {
    emulate -L zsh
    ai_repo
    ai profile cwf || { show; return 1; }
    print -r -- two > "$repo/src/file.txt"
    g commit -qam 'edit under cwf' || return 2
    local n
    for n in AGENTS.md CLAUDE.md; do
      [[ $(g ls-tree HEAD -- "$n") == "120000 blob "*$'\t'"$n" ]] || { g ls-tree HEAD; return 3; }
      [[ $(g cat-file -p "HEAD:$n") == ai/AGENTS.md ]] || return 4
    done
    [[ $(<"$repo/AGENTS.md") == 'rendered by cwf' ]] || return 5
    clean
  }
  It 'keeps the links in a commit made under a rendered profile'
    When run commit_case
    The status should be success
  End

  # render_repo: a repository with a two-slot template.
  render_repo() {
    emulate -L zsh
    ai_repo
    printf '%s\n' '<!-- head -->' '# Title' '' '<!-- slot: alpha -->' '' 'text {{ kept }}' '<!-- slot: beta --> extra' ' <!-- slot: beta -->' '<!-- slot: beta -->' 'end' > "$repo/ai/AGENTS.md.template"
    printf '\n \n\t\nA1\n\n  A2\n \n\n' > "$repo/ai/ext/slots/alpha.md"
    printf 'B1\n' > "$repo/ai/ext/slots/beta.md"
    printf '%s\n' '<!-- head -->' '# Title' '' 'A1' '' '  A2' '' 'text {{ kept }}' '<!-- slot: beta --> extra' ' <!-- slot: beta -->' 'B1' 'end' > "$TEST_ROOT/expected"
  }

  render_case() {
    emulate -L zsh
    render_repo
    ai render --check; [[ $? == 1 && $(<"$TEST_ROOT/err") == *"run 'marksharc ai render'"* ]] || { show; return 1; }
    [[ $(<"$repo/ai/AGENTS.md") == $'# Guide\n\nOverview text.' ]] || return 2
    ai render || { show; return 3; }
    [[ $(<"$TEST_ROOT/out") == 'marksharc: rendered ai/AGENTS.md' ]] || { show; return 4; }
    cmp "$repo/ai/AGENTS.md" "$TEST_ROOT/expected" || { od -c "$repo/ai/AGENTS.md"; return 5; }
    ai render --check || { show; return 6; }
    [[ ! -s $TEST_ROOT/out && ! -s $TEST_ROOT/err ]] || { show; return 7; }
    ai render || return 8
    [[ $(<"$TEST_ROOT/out") == 'marksharc: ai/AGENTS.md is current' ]] || { show; return 9; }
    cmp "$repo/ai/AGENTS.md" "$TEST_ROOT/expected" || return 10
    [[ $(ls -A "$repo/ai") == $'AGENTS.md\nAGENTS.md.template\ncwf-settings.yaml\next' ]] || { ls -A "$repo/ai"; return 11; }
    # The final newline is the template's own.
    printf 'top\n<!-- slot: beta -->' > "$repo/ai/AGENTS.md.template"
    ai render || return 12
    printf 'top\nB1' | cmp - "$repo/ai/AGENTS.md" || return 13
  }
  It 'renders slots without their outer blank lines, copies other lines verbatim and checks currency'
    When run render_case
    The status should be success
  End

  render_error_case() {
    emulate -L zsh
    render_repo
    ai render || return 1
    cp "$repo/ai/AGENTS.md" "$TEST_ROOT/rendered"
    print -r -- '<!-- slot: gamma -->' >> "$repo/ai/AGENTS.md.template"
    ai render; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'slot gamma'*'missing'* ]] || { show; return 2; }
    cmp "$repo/ai/AGENTS.md" "$TEST_ROOT/rendered" || return 3
    ai render --check; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'slot gamma'* ]] || { show; return 4; }
    print -r -- 'G {{ value }}' > "$repo/ai/ext/slots/gamma.md"
    ai render; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'slot gamma'*'{{'* ]] || { show; return 5; }
    cmp "$repo/ai/AGENTS.md" "$TEST_ROOT/rendered" || return 6
    # A stale guide fails the check and is left as it is.
    rm "$repo/ai/ext/slots/gamma.md"
    print -r -- 'B2' > "$repo/ai/ext/slots/beta.md"
    printf '%s\n' '<!-- slot: beta -->' > "$repo/ai/AGENTS.md.template"
    ai render --check; [[ $? == 1 ]] || { show; return 7; }
    cmp "$repo/ai/AGENTS.md" "$TEST_ROOT/rendered"
  }
  It 'fails on a missing slot or a slot with {{, writing nothing'
    When run render_error_case
    The status should be success
  End

  manifest_case() {
    emulate -L zsh
    ai_repo
    ai profile cwf || { show; return 1; }
    # The manifest names CLAUDE.md (and a docs/AGENTS.md), but not the hand-written AGENTS.md.
    print -r -- '{"files": [{"path": "docs/AGENTS.md"}, {"path" :  "CLAUDE.md"}]}' > "$repo/.cwf-ai-manifest.json"
    print -r -- mine > "$repo/AGENTS.md"
    local before=$(snap)
    : > "$OPLOG"
    ai profile generic; [[ $? == 1 && $(<"$TEST_ROOT/err") == *"AGENTS.md is not a link"*"manifest names it"* ]] || { show; return 2; }
    ai profile cwf; [[ $? == 1 && $(<"$TEST_ROOT/err") == *"AGENTS.md is not a link"* ]] || { show; return 3; }
    [[ $(snap) == "$before" && ! -s $OPLOG && $(<"$repo/CLAUDE.md") == 'rendered by cwf' && $(<"$repo/AGENTS.md") == mine ]] || return 4
    # Once the manifest names it, the tool owns it and the switch runs.
    print -r -- '{"files": [{"path": "CLAUDE.md"}, {"path":"AGENTS.md"}]}' > "$repo/.cwf-ai-manifest.json"
    ai profile generic || { show; return 5; }
    [[ $(tools_called) == 'cwf ai remove --force' ]] || { show; return 6; }
    links_ok || return 7
    clean
  }
  It 'refuses a root file that a present manifest does not name, before the render is removed'
    When run manifest_case
    The status should be success
  End

  help_case() {
    emulate -L zsh
    ai_stubs
    local a
    for a in --help -h help 'profile --help' 'render -h'; do
      AI_CWD=$TEST_ROOT ai ${=a} || { show; return 1; }
      [[ $(<"$TEST_ROOT/out") == Usage:*'ai profile generic'*'ai profile cwft [<variant>]'*'ai render [--check]'* && ! -s $TEST_ROOT/err ]] || { show; return 2; }
    done
    AI_CWD=$TEST_ROOT ai; [[ $? == 2 && ! -s $TEST_ROOT/out && $(<"$TEST_ROOT/err") == Usage:* ]] || { show; return 3; }
    AI_CWD=$TEST_ROOT ai bogus; [[ $? == 2 && ! -s $TEST_ROOT/out && $(<"$TEST_ROOT/err") == *'unknown action: bogus'*Usage:* ]] || { show; return 4; }
  }
  It 'prints the usage on stdout and exits 0 for --help, -h and help'
    When run help_case
    The status should be success
  End

  install_early_case() {
    emulate -L zsh
    ai_repo
    cp "$repo/.gitignore" "$TEST_ROOT/gitignore-before"
    STUB_INSTALL_FAIL_EARLY=1 ai profile cwf
    local rc=$? err=$(<"$TEST_ROOT/err")
    [[ $rc == 1 && $err == *"'cwf ai install --force' failed, and returning to generic stopped"*'AGENTS.md CLAUDE.md'*"run 'marksharc ai profile generic'"* && $err != *'returned to generic'* ]] || { show; return 1; }
    [[ $(tools_called) == 'cwf ai install --force' ]] || { show; return 2; }
    cmp "$repo/.gitignore" "$TEST_ROOT/gitignore-before" || return 3
    # Once the user removes what the tool left, the rerun finishes the return.
    rm "$repo/AGENTS.md" "$repo/CLAUDE.md"
    ai profile generic || { show; return 4; }
    [[ $(<"$TEST_ROOT/out") == 'marksharc: ai profile generic' ]] || { show; return 5; }
    links_ok || return 6
    [[ ! -e $repo/.marksharc-ai-profile && ! -e $repo/.cwf-settings.yaml && ! -e $repo/.cwf ]] || return 7
    clean
  }
  It 'says what is left when an install fails before its manifest, and a rerun of generic recovers'
    When run install_early_case
    The status should be success
  End

  git_busy_case() {
    emulate -L zsh
    ai_repo
    # Locked while switching to a profile.
    : > "$repo/.git/index.lock"
    ai profile cwf; [[ $? == 1 && $(<"$TEST_ROOT/err") == *"run 'marksharc ai profile generic' again once git is free"* ]] || { show; return 1; }
    rm "$repo/.git/index.lock"
    ai profile generic || { show; return 2; }
    links_ok || return 3
    clean || return 4
    # Locked while returning to generic.
    ai profile cwf || { show; return 5; }
    : > "$repo/.git/index.lock"
    ai profile generic; [[ $? == 1 && $(<"$TEST_ROOT/err") == *"again once git is free"* ]] || { show; return 6; }
    rm "$repo/.git/index.lock"
    ai profile generic || { show; return 7; }
    links_ok || return 8
    [[ ! -e $repo/.marksharc-ai-profile && ! -e $repo/.cwf ]] || return 9
    clean
  }
  It 'tells the user to run generic again when git is busy, and that rerun recovers'
    When run git_busy_case
    The status should be success
  End

  interrupt_case() {
    emulate -L zsh
    ai_repo
    cp "$repo/.gitignore" "$TEST_ROOT/gitignore-before"
    STUB_INTERRUPT=1 ai profile cwf; [[ $? == 130 && $(<"$TEST_ROOT/err") == *interrupted* ]] || { show; return 1; }
    cmp "$repo/.gitignore" "$TEST_ROOT/gitignore-before" || return 2
    ai profile generic || { show; return 3; }
    cmp "$repo/.gitignore" "$TEST_ROOT/gitignore-before" || return 4
    links_ok || return 5
    clean
  }
  It 'restores .gitignore and exits 130 when interrupted during the tool run'
    When run interrupt_case
    The status should be success
  End

  state_case() {
    emulate -L zsh
    ai_repo
    local content args before
    for content in '' garbage cwf 'cwf lite extra' 'other lite' 'cwf Bad'; do
      print -rn -- "$content" > "$repo/.marksharc-ai-profile"
      before=$(snap)
      for args in '' generic cwf; do
        ai profile ${=args}; [[ $? == 1 && $(<"$TEST_ROOT/err") == *".marksharc-ai-profile does not hold '<tool> <variant>'"* ]] || { show; return 1; }
      done
      [[ $(snap) == "$before" && ! -s $OPLOG ]] || return 2
    done
  }
  It 'refuses an empty or corrupt .marksharc-ai-profile, changing nothing'
    When run state_case
    The status should be success
  End

  cwft_unmanaged_case() {
    emulate -L zsh
    ai_repo
    rm "$repo/AGENTS.md" "$repo/CLAUDE.md"
    ( cd "$repo" && cwft ai install --force ) > /dev/null || return 1
    g checkout -- .gitignore
    ai profile || return 2
    [[ $(<"$TEST_ROOT/out") == 'cwft unmanaged' ]] || { show; return 3; }
    : > "$OPLOG"
    ai profile cwf || { show; return 4; }
    [[ $(tools_called) == $'cwft ai remove --force\ncwf ai install --force' ]] || { show; return 5; }
    [[ $(<"$repo/.marksharc-ai-profile") == 'cwf lite' && ! -e $repo/.cwft-ai-manifest.json ]] || return 6
    clean
  }
  It 'reports a cwft render it did not make and replaces it with a cwf profile'
    When run cwft_unmanaged_case
    The status should be success
  End

  render_new_case() {
    emulate -L zsh
    render_repo
    rm "$repo/ai/AGENTS.md"
    ai render --check; [[ $? == 1 && ! -e $repo/ai/AGENTS.md ]] || { show; return 1; }
    ai render || { show; return 2; }
    cmp "$repo/ai/AGENTS.md" "$TEST_ROOT/expected" || return 3
    # The profile actions still need the guide.
    rm "$repo/ai/AGENTS.md"
    ai profile; [[ $? == 1 && $(<"$TEST_ROOT/err") == *'has no ai/AGENTS.md,'* ]] || { show; return 4; }
  }
  It 'creates ai/AGENTS.md from the template when it does not exist yet'
    When run render_new_case
    The status should be success
  End
End
