#!/usr/bin/env bash
# 将 ui-automation-harness 技能复制到 Cursor / Claude Code / OpenClaw 约定目录。
# 在本仓库根目录执行: bash scripts/install-ui-automation-harness-skill.sh

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${ROOT}/.cursor/skills/ui-automation-harness"
NAME="ui-automation-harness"

if [[ ! -f "${SRC}/SKILL.md" ]]; then
  echo "error: missing ${SRC}/SKILL.md (run from repo root)" >&2
  exit 1
fi

copy_skill() {
  local dest_parent="$1"
  local label="$2"
  mkdir -p "${dest_parent}"
  local dest="${dest_parent}/${NAME}"
  if [[ -e "${dest}" ]]; then
    local bak="${dest}.bak.$(date +%Y%m%d%H%M%S)"
    echo "backup existing ${label} -> ${bak}"
    mv "${dest}" "${bak}"
  fi
  cp -a "${SRC}" "${dest}"
  echo "installed ${label}: ${dest}"
}

INSTALL_CURSOR="${INSTALL_CURSOR:-1}"
INSTALL_CLAUDE="${INSTALL_CLAUDE:-1}"
INSTALL_OPENCLAW_USER="${INSTALL_OPENCLAW_USER:-1}"

if [[ "${INSTALL_CURSOR}" == "1" ]]; then
  copy_skill "${HOME}/.cursor/skills" "Cursor user skills"
fi

if [[ "${INSTALL_CLAUDE}" == "1" ]]; then
  copy_skill "${HOME}/.claude/skills" "Claude Code user skills"
fi

if [[ "${INSTALL_OPENCLAW_USER}" == "1" ]]; then
  copy_skill "${HOME}/.openclaw/skills" "OpenClaw user skills"
fi

if [[ -n "${OPENCLAW_WORKSPACE_SKILLS:-}" ]]; then
  copy_skill "${OPENCLAW_WORKSPACE_SKILLS}" "OpenClaw workspace skills"
fi

echo "done."
