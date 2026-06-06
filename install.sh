#!/usr/bin/env bash
set -euo pipefail

SCRIPT_PATH="${BASH_SOURCE[0]:-$0}"
if [ -f "$SCRIPT_PATH" ]; then
  SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$SCRIPT_PATH")" && pwd)"
  DEFAULT_SKILLS_DIR="$SCRIPT_DIR/skills"
else
  SCRIPT_DIR="$(pwd)"
  DEFAULT_SKILLS_DIR=""
fi

DEFAULT_REPO_URL="https://github.com/liuyuxuan0723/skills.git"
DEFAULT_REPO_BRANCH="master"
REPO_URL="${REPO_URL:-$DEFAULT_REPO_URL}"
REPO_BRANCH="${REPO_BRANCH:-$DEFAULT_REPO_BRANCH}"
SKILLS_DIR="${SKILLS_DIR:-$DEFAULT_SKILLS_DIR}"
CODEX_SKILLS_DIR="${CODEX_SKILLS_DIR:-${CODEX_HOME:-$HOME/.codex}/skills}"
CLAUDE_SKILLS_DIR="${CLAUDE_SKILLS_DIR:-${CLAUDE_HOME:-$HOME/.claude}/skills}"

INSTALL_CODEX=1
INSTALL_CLAUDE=1
DRY_RUN=0
CLEAN=0
LIST=0
INTERACTIVE=0
BOOTSTRAP_DIR=""
SELECTED_SKILLS=()

cleanup() {
  if [ -n "$BOOTSTRAP_DIR" ] && [ -d "$BOOTSTRAP_DIR" ]; then
    rm -rf "$BOOTSTRAP_DIR"
  fi
}
trap cleanup EXIT

usage() {
  cat <<'EOF'
Install this repository's skills into global Codex and Claude skill directories.

Usage:
  ./install.sh [options]

Options:
  --all             Install to Codex and Claude (default)
  --codex           Install only to Codex: ~/.codex/skills
  --claude          Install only to Claude: ~/.claude/skills
  --skill NAME      Install only one skill. Can be repeated.
  -i, --interactive Select skills interactively.
  --clean           Remove each target skill directory before copying it
  --dry-run         Print what would be installed without changing files
  --list            List available skills and exit
  -h, --help        Show this help

Environment:
  SKILLS_DIR        Source skills directory. Defaults to ./skills when running locally
  REPO_URL          Repository URL used by curl-pipe installs
  REPO_BRANCH       Repository branch used by curl-pipe installs
  CODEX_HOME        Codex home. Defaults to ~/.codex
  CLAUDE_HOME       Claude home. Defaults to ~/.claude
  CODEX_SKILLS_DIR  Exact Codex target directory override
  CLAUDE_SKILLS_DIR Exact Claude target directory override
EOF
}

die() {
  printf 'install.sh: %s\n' "$*" >&2
  exit 1
}

available_skills() {
  find "$SKILLS_DIR" -mindepth 2 -maxdepth 2 -name SKILL.md -exec dirname {} \; | while IFS= read -r skill_dir; do
    basename "$skill_dir"
  done | sort
}

bootstrap_repo() {
  BOOTSTRAP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/skills-install.XXXXXX")"

  if command -v git >/dev/null 2>&1; then
    printf 'Downloading skills repository from %s (%s)...\n' "$REPO_URL" "$REPO_BRANCH"
    git clone --quiet --depth 1 --branch "$REPO_BRANCH" "$REPO_URL" "$BOOTSTRAP_DIR/repo"
    SKILLS_DIR="$BOOTSTRAP_DIR/repo/skills"
    return
  fi

  if command -v curl >/dev/null 2>&1 && command -v tar >/dev/null 2>&1; then
    local archive_url archive_dir
    archive_url="${REPO_URL%.git}/archive/refs/heads/$REPO_BRANCH.tar.gz"
    printf 'Downloading skills archive from %s...\n' "$archive_url"
    curl -fsSL "$archive_url" | tar -xz -C "$BOOTSTRAP_DIR"
    archive_dir="$(find "$BOOTSTRAP_DIR" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
    SKILLS_DIR="$archive_dir/skills"
    return
  fi

  die "skills directory not found and neither git nor curl+tar is available"
}

ensure_skills_dir() {
  if [ ! -d "$SKILLS_DIR" ]; then
    bootstrap_repo
  fi

  [ -d "$SKILLS_DIR" ] || die "skills directory not found: $SKILLS_DIR"
}

read_tty() {
  local prompt="$1"
  local value

  if { printf '%s' "$prompt" > /dev/tty; } 2>/dev/null && IFS= read -r value < /dev/tty 2>/dev/null; then
    printf '%s' "$value"
    return
  fi

  [ -t 0 ] || die "interactive mode requires a terminal"
  printf '%s' "$prompt" >&2
  IFS= read -r value
  printf '%s' "$value"
}

print_interactive() {
  if ! { printf '%s' "$1" > /dev/tty; } 2>/dev/null; then
    printf '%s' "$1" >&2
  fi
}

has_selected_skills() {
  [ -n "${SELECTED_SKILLS[*]:-}" ]
}

select_skills_interactively() {
  local skill_names=()
  local skill_name input token index

  while IFS= read -r skill_name; do
    skill_names+=("$skill_name")
  done < <(available_skills)

  [ "${#skill_names[@]}" -gt 0 ] || die "no skills found in $SKILLS_DIR"

  print_interactive $'\nAvailable skills:\n'
  index=1
  for skill_name in "${skill_names[@]}"; do
    print_interactive "  $index) $skill_name"$'\n'
    index=$((index + 1))
  done

  input="$(read_tty $'\nChoose skills by number or name, separated by spaces. Empty = all: ')"
  input="${input//,/ }"

  if [ -z "$input" ] || [ "$input" = "all" ] || [ "$input" = "*" ]; then
    SELECTED_SKILLS=("${skill_names[@]}")
    return
  fi

  SELECTED_SKILLS=()
  for token in $input; do
    if [[ "$token" =~ ^[0-9]+$ ]]; then
      [ "$token" -ge 1 ] && [ "$token" -le "${#skill_names[@]}" ] || die "invalid skill number: $token"
      skill_name="${skill_names[$((token - 1))]}"
    else
      skill_name="$token"
      [ -f "$SKILLS_DIR/$skill_name/SKILL.md" ] || die "invalid skill name: $skill_name"
    fi

    case " ${SELECTED_SKILLS[*]:-} " in
      *" $skill_name "*) ;;
      *) SELECTED_SKILLS+=("$skill_name") ;;
    esac
  done
}

copy_skill() {
  local skill_name="$1"
  local target_root="$2"
  local source_dir="$SKILLS_DIR/$skill_name"
  local target_dir="$target_root/$skill_name"

  [ -d "$source_dir" ] || die "skill not found: $skill_name"
  [ -f "$source_dir/SKILL.md" ] || die "not a valid skill directory: $source_dir"

  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] install %s -> %s\n' "$source_dir" "$target_dir"
    return
  fi

  mkdir -p "$target_root"
  if [ "$CLEAN" -eq 1 ] && [ -e "$target_dir" ]; then
    rm -rf "$target_dir"
  fi
  cp -R "$source_dir" "$target_root/"
  printf 'Installed %s -> %s\n' "$skill_name" "$target_dir"
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --all)
      INSTALL_CODEX=1
      INSTALL_CLAUDE=1
      ;;
    --codex)
      INSTALL_CODEX=1
      INSTALL_CLAUDE=0
      ;;
    --claude)
      INSTALL_CODEX=0
      INSTALL_CLAUDE=1
      ;;
    --skill)
      [ "$#" -ge 2 ] || die "--skill requires a name"
      SELECTED_SKILLS+=("$2")
      shift
      ;;
    -i|--interactive)
      INTERACTIVE=1
      ;;
    --clean)
      CLEAN=1
      ;;
    --dry-run)
      DRY_RUN=1
      ;;
    --list)
      LIST=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "unknown option: $1"
      ;;
  esac
  shift
done

ensure_skills_dir

if [ "$LIST" -eq 1 ]; then
  available_skills
  exit 0
fi

if [ "$INTERACTIVE" -eq 1 ]; then
  select_skills_interactively
elif ! has_selected_skills; then
  while IFS= read -r skill_name; do
    SELECTED_SKILLS+=("$skill_name")
  done < <(available_skills)
fi

has_selected_skills || die "no skills selected"

for skill_name in "${SELECTED_SKILLS[@]}"; do
  if [ "$INSTALL_CODEX" -eq 1 ]; then
    copy_skill "$skill_name" "$CODEX_SKILLS_DIR"
  fi
  if [ "$INSTALL_CLAUDE" -eq 1 ]; then
    copy_skill "$skill_name" "$CLAUDE_SKILLS_DIR"
  fi
done
