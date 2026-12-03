#!/bin/bash
# Lint the shell scripts and run tests/.  Run it by hand; .git/hooks/pre-commit runs it too.
# Install the hook once in each clone: printf '#!/bin/sh\nexec "$(git rev-parse --show-toplevel)/check.sh"\n' > .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit
cd "$(dirname "$0")" || exit 1
# A git hook exports GIT_* variables, which would send a test's own git calls to this repo.
unset "${!GIT_@}"
failed=0
fail() { echo "check: $*" >&2; failed=1; }
skip() { echo "check: skipped $*" >&2; }

# Scope: tracked files with a shell shebang.  Shell config that you source and run by hand, such
# as ze-nuke in .zshrc.personal, is not a script and may stop every match on purpose.
# shortcut: reads the working tree, not the staged snapshot; check `git show :path` if a partial
# commit lets a fault through.
shell_scripts=()
sh_scripts=()
while IFS= read -r -d '' file; do
    case "$(head -n 1 "$file" 2> /dev/null)" in
        '#!'*zsh*) shell_scripts+=("$file") ;;
        '#!'*bash* | '#!'*/sh | '#!'*' sh') shell_scripts+=("$file"); sh_scripts+=("$file") ;;
    esac
done < <(git ls-files -z)

# A match by command line can stop a process that the script did not start.
grep -nE '(^|[^[:alnum:]_])(pkill|pgrep)[[:space:]]([^|;&]*[[:space:]])?(-[[:alnum:]]*f[[:alnum:]]*|--full)([[:space:]]|$)' \
    "${shell_scripts[@]}" /dev/null &&
    fail "do not match by command line (the -f option of pgrep and pkill): keep the PID that you start"

# writebackup.sh is vendored (Ingo Karkat), so its warnings stay as upstream wrote them.
if command -v shellcheck > /dev/null; then
    lint=()
    for file in "${sh_scripts[@]}"; do
        [ "$file" = local/bin/writebackup.sh ] || lint+=("$file")
    done
    shellcheck -S warning "${lint[@]}" || fail "shellcheck"
else
    skip "shellcheck: not installed"
fi

kitty="$(command -v kitty || echo /Applications/kitty.app/Contents/MacOS/kitty)"
shopt -s nullglob
for test in tests/*; do
    case "$test" in
        tests/toggle-noise.sh)
            if [ "$(uname)" = Darwin ]; then bash "$test" || fail "$test"; else skip "$test: macOS only"; fi
            ;;
        # This test sources .zshrc, which downloads zimfw into $HOME when it is missing.
        tests/zsh-eza-aliases.sh)
            if [ -e "$HOME/.zim/zimfw.zsh" ]; then bash "$test" || fail "$test"; else skip "$test: zimfw not installed"; fi
            ;;
        *.sh) bash "$test" || fail "$test" ;;
        *.zsh) zsh "$test" || fail "$test" ;;
        # kitty's Python drops `assert` statements, so these tests use Mock's assert_* methods.
        *.py)
            if [ -x "$kitty" ]; then
                "$kitty" +runpy "import runpy; runpy.run_path('$test')" || fail "$test"
            else
                skip "$test: kitty not installed"
            fi
            ;;
        *) fail "$test: no runner for this file type" ;;
    esac
done

exit "$failed"
