#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

AGENTS_DIR="${AGENTS_DIR:-$HOME/.agents}"
REPO_ROOT="$AGENTS_DIR/repo"
SKILLS_ROOT="$AGENTS_DIR/skills"
BACKUP_STAMP="$(date +%Y%m%d-%H%M%S)"

MY_SKILLS_REPO="${MY_SKILLS_REPO:-https://github.com/lvguanjun/skills.git}"
MATT_SKILLS_REPO="${MATT_SKILLS_REPO:-https://github.com/mattpocock/skills.git}"

sync_repo() {
  local repo_url="$1"
  local target_dir="$2"

  if [ -d "$target_dir/.git" ]; then
    echo "[sync] updating $target_dir"
    git -C "$target_dir" pull --ff-only
  elif [ -e "$target_dir" ]; then
    echo "[error] $target_dir exists and is not a git repository" >&2
    return 1
  else
    echo "[sync] cloning $repo_url -> $target_dir"
    git clone "$repo_url" "$target_dir"
  fi
}

link_skill() {
  local relative_target="$1"
  local link_name="$2"
  local link_path="$SKILLS_ROOT/$link_name"

  if [ -L "$link_path" ]; then
    ln -sfn "$relative_target" "$link_path"
  elif [ -e "$link_path" ]; then
    local backup_dir="$AGENTS_DIR/.backup/$BACKUP_STAMP"
    mkdir -p "$backup_dir"
    mv "$link_path" "$backup_dir/$link_name"
    echo "[backup] moved existing $link_path -> $backup_dir/$link_name"
    ln -sfn "$relative_target" "$link_path"
  else
    ln -sfn "$relative_target" "$link_path"
  fi
  echo "[link] $link_path -> $relative_target"
}

main() {
  if ! command -v git >/dev/null 2>&1; then
    echo "[error] git is required" >&2
    exit 1
  fi

  mkdir -p "$REPO_ROOT" "$SKILLS_ROOT"

  local my_repo_dir="$REPO_ROOT/my-skills"
  local matt_repo_dir="$REPO_ROOT/mattpocock-skills"

  sync_repo "$MY_SKILLS_REPO" "$my_repo_dir"
  sync_repo "$MATT_SKILLS_REPO" "$matt_repo_dir"

  local skill_dir skill_name
  for skill_dir in "$my_repo_dir/skills"/*/; do
    [ -f "$skill_dir/SKILL.md" ] || continue
    skill_name="$(basename "$skill_dir")"
    link_skill "../repo/my-skills/skills/$skill_name" "$skill_name"
  done

  link_skill "../repo/mattpocock-skills/skills/engineering" "engineering"
  link_skill "../repo/mattpocock-skills/skills/productivity" "productivity"

  if ! command -v npx >/dev/null 2>&1; then
    echo "[warn] npx not found; mcp-deepwiki requires Node.js/npx" >&2
  fi

  echo "[done] skills ready in $SKILLS_ROOT"
}

main "$@"
