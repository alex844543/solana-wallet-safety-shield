#!/usr/bin/env bash

# ============================================================
# install.sh — solana-wallet-safety-shield
# Installs the skill into a Solana AI Kit agent project
# ============================================================

set -e

SKILL_NAME="wallet-safety-shield"
SKILL_SRC="./skill"
DEFAULT_DEST="./skills/$SKILL_NAME"

echo ""
echo "🛡️  solana-wallet-safety-shield — Skill Installer"
echo "=================================================="
echo ""

# ── Detect destination ─────────────────────────────────────
if [ -n "$1" ]; then
  DEST="$1/$SKILL_NAME"
else
  DEST="$DEFAULT_DEST"
fi

# ── Validate skill source ──────────────────────────────────
if [ ! -d "$SKILL_SRC" ]; then
  echo "❌ Error: skill/ directory not found."
  echo "   Run this script from the root of solana-wallet-safety-shield."
  exit 1
fi

# ── Check for existing install ────────────────────────────
if [ -d "$DEST" ]; then
  echo "⚠️  Skill already installed at: $DEST"
  read -rp "   Overwrite? [y/N] " confirm
  if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    echo "   Aborted."
    exit 0
  fi
  rm -rf "$DEST"
fi

# ── Copy skill files ──────────────────────────────────────
mkdir -p "$DEST"
cp -r "$SKILL_SRC"/. "$DEST/"

echo "✅ Skill installed to: $DEST"
echo ""

# ── Print config snippet ──────────────────────────────────
echo "📋 Add this to your agent config (agent.config.json or equivalent):"
echo ""
echo '   {'
echo '     "skills": ['
echo '       {'
echo "         \"name\": \"$SKILL_NAME\","
echo "         \"entry\": \"skills/$SKILL_NAME/SKILL.md\""
echo '       }'
echo '     ]'
echo '   }'
echo ""
echo "🚀 Done! Your agent now has Solana wallet security capabilities."
echo ""
