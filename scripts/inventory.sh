#!/usr/bin/env bash
# Read-only repository inventory for the "What Did My AI Build?" skill.
# It never writes to the analyzed repository and never prints file contents.
#
# Usage: bash inventory.sh [repo-path]
# Default repo-path: current directory.
#
# Works with or without git, on macOS (BSD find) and Linux (GNU find).

set -u

REPO="${1:-.}"

if [ ! -d "$REPO" ]; then
  echo "ERROR: not a directory: $REPO" >&2
  exit 1
fi

cd "$REPO" || exit 1
REPO_ABS="$(pwd)"

is_git=0
git rev-parse --git-dir >/dev/null 2>&1 && is_git=1

EXCLUDE_DIRS=(
  .git node_modules vendor dist build target .venv venv __pycache__
  .next .nuxt .svelte-kit coverage .terraform .idea .vscode
)

# Print every file that counts as "source of the project".
list_files_z() {
  if [ "$is_git" = 1 ]; then
    git ls-files -z --cached --others --exclude-standard 2>/dev/null
  else
    local prune=()
    local d
    for d in "${EXCLUDE_DIRS[@]}"; do prune+=( -name "$d" -o ); done
    unset 'prune[${#prune[@]}-1]'
    find . \( "${prune[@]}" \) -prune -o -type f -print0 2>/dev/null
  fi
}

list_files() { list_files_z | tr '\0' '\n'; }

hr() { echo; echo "== $1"; echo; }

hr "Repository"
echo "path:      $REPO_ABS"
echo "git:       $([ "$is_git" = 1 ] && echo yes || echo no)"
if [ "$is_git" = 1 ]; then
  echo "branch:    $(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo '-')"
  echo "commits:   $(git rev-list --count HEAD 2>/dev/null || echo 0)"
  echo "first:     $(git log --reverse --format=%cs 2>/dev/null | head -1)"
  echo "last:      $(git log -1 --format=%cs 2>/dev/null)"
  echo "authors:   $(git shortlog -sn --all 2>/dev/null | wc -l | tr -d ' ')"
  echo "dirty:     $(git status --porcelain 2>/dev/null | wc -l | tr -d ' ') changed paths"
  git shortlog -sn --all 2>/dev/null | head -5
else
  echo "branch:    -"
  echo "commits:   0 (not a git repository)"
fi

hr "Size"
echo "project files: $(list_files | wc -l | tr -d ' ')"
echo "total size:    $(du -sh . 2>/dev/null | cut -f1) (including excluded dirs)"

hr "Files by extension (top 15)"
list_files | sed 's/.*\///' \
  | awk -F. 'NF>1 {print $NF} NF==1 {print "(none)"}' \
  | tr 'A-Z' 'a-z' | sort | uniq -c | sort -rn | head -15

hr "Top-level directories (project file count)"
ALL_FILES="$(list_files | sed 's|^\./||')"
for d in */; do
  [ -d "$d" ] || continue
  n=$(printf '%s\n' "$ALL_FILES" | grep -c "^$d" || true)
  [ "${n:-0}" -gt 0 ] && echo "$n  $d"
done | sort -rn | head -15

hr "Manifests"
found=0
for f in package.json go.mod Cargo.toml pyproject.toml requirements.txt setup.py \
         pom.xml build.gradle build.gradle.kts composer.json Gemfile \
         mix.exs pubspec.yaml CMakeLists.txt; do
  [ -f "$f" ] && { echo "  $f"; found=1; }
done
[ "$found" = 0 ] && echo "  none found"

hr "Runtime / infrastructure"
found=0
for f in Dockerfile docker-compose.yml docker-compose.yaml compose.yml compose.yaml \
         Makefile .env .env.example .env.sample \
         .github/workflows .gitlab-ci.yml Jenkinsfile .circleci \
         helm Chart.yaml k8s kubernetes terraform .terraform.lock.hcl \
         ansible ansible.cfg playbook.yml; do
  [ -e "$f" ] && { echo "  $f"; found=1; }
done
[ "$found" = 0 ] && echo "  none found"

hr "Tests"
echo "test files: $(list_files | grep -Eci '(^|/)(tests?|spec|__tests__)/|(_test\.|\.test\.|\.spec\.)')"
for d in tests test __tests__ spec; do
  [ -d "$d" ] && echo "  $d/ present"
done

hr "Documentation"
echo "markdown files: $(list_files | grep -ci '\.md$')"
for f in README.md README.rst README.txt CONTRIBUTING.md CHANGELOG.md \
         AGENTS.md CLAUDE.md ARCHITECTURE.md docs; do
  [ -e "$f" ] && echo "  $f"
done

hr "Potential secrets (names only, values never shown)"
list_files \
  | grep -Ei '(^|/)(\.env(\..*)?|.*\.pem|.*\.key|id_rsa|id_ed25519|.*\.p12|.*\.pfx|secrets?\.(ya?ml|json|toml))$' \
  | grep -v -E '\.(example|sample|template|dist)$' | head -20

hr "TODO / FIXME / HACK"
if [ "$is_git" = 1 ]; then
  n=$(git grep -nE 'TODO|FIXME|HACK|XXX' 2>/dev/null | wc -l | tr -d ' ')
else
  n=$(list_files_z | xargs -0 grep -nE 'TODO|FIXME|HACK|XXX' 2>/dev/null | wc -l | tr -d ' ')
fi
echo "occurrences: $n"

hr "Largest files (top 10)"
list_files_z | xargs -0 du -k 2>/dev/null | sort -rn | head -10 \
  | awk '{printf "%8d KB  %s\n", $1, $2}'

hr "Lines of code by language"
list_files_z | xargs -0 wc -l 2>/dev/null | awk '
  $2 != "total" {
    n = split($2, p, ".")
    ext = (n > 1) ? p[n] : "(none)"
    lines[ext] += $1
  }
  END { for (e in lines) printf "%8d  %s\n", lines[e], e }
' | sort -rn | head -12

echo
echo "Done. This inventory is read-only; nothing was modified."
