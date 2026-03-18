#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════
#  PricePulse — Update & Push to GitHub
#  Copies all updated files into the repo folder and pushes.
#
#  Usage:
#    chmod +x push-update.sh
#    ./push-update.sh
#
#  Run from your Downloads folder after downloading the
#  updated files from Claude, OR place it in the repo folder.
# ═══════════════════════════════════════════════════════════

set -e

CYAN='\033[0;36m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; BOLD='\033[1m'; NC='\033[0m'
ok()   { echo -e "  ${GREEN}✓ $1${NC}"; }
warn() { echo -e "  ${YELLOW}⚠ $1${NC}"; }
err()  { echo -e "  ${RED}✗ $1${NC}"; exit 1; }
step() { echo -e "\n${CYAN}${BOLD}▶ $1${NC}"; }

REPO_DIR="$HOME/Scripts/Pricepoint/pricepulse-repo"
DOWNLOADS="$HOME/Downloads"

echo ""
echo -e "${BOLD}╔══════════════════════════════════════╗${NC}"
echo -e "${BOLD}║   PricePulse — Sync & Push v1.3.0   ║${NC}"
echo -e "${BOLD}╚══════════════════════════════════════╝${NC}"

# ── Check repo dir exists ────────────────────────────────────
step "Checking repo directory"
if [[ ! -d "$REPO_DIR/.git" ]]; then
  err "Repo not found at $REPO_DIR — run setup-github.sh first"
fi
ok "Repo found: $REPO_DIR"

# ── Copy updated files from Downloads ────────────────────────
step "Copying updated files into repo"

FILES=(
  "pricepulse.html"
  "README.md"
  "CHANGELOG.md"
  "CONTRIBUTING.md"
  "architecture.md"
)

for f in "${FILES[@]}"; do
  src="$DOWNLOADS/$f"
  # architecture.md goes into docs/
  if [[ "$f" == "architecture.md" ]]; then
    dst="$REPO_DIR/docs/architecture.md"
  else
    dst="$REPO_DIR/$f"
  fi

  if [[ -f "$src" ]]; then
    cp "$src" "$dst"
    ok "Copied $f"
  else
    warn "$f not found in Downloads — skipping"
  fi
done

# ── Git add, commit, push ─────────────────────────────────────
step "Committing changes"
cd "$REPO_DIR"

# Check if there's anything to commit
if git diff --quiet && git diff --cached --quiet; then
  warn "No changes detected — nothing to commit"
  exit 0
fi

git add .
git status --short

echo ""
read -p "  Commit message [Press Enter for default]: " MSG
if [[ -z "$MSG" ]]; then
  MSG="feat: v1.3.0 — search history, price change tracking, desktop launcher, icon integration"
fi

git commit -m "$MSG"
ok "Committed: $MSG"

step "Pushing to GitHub"
git push
ok "Pushed to GitHub!"

echo ""
echo -e "${GREEN}${BOLD}╔══════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}${BOLD}║  ✓ PricePulse v1.3.0 live on GitHub!        ║${NC}"
echo -e "${GREEN}${BOLD}╚══════════════════════════════════════════════╝${NC}"
echo ""
REMOTE=$(git remote get-url origin 2>/dev/null || echo "your GitHub repo")
echo -e "  ${CYAN}$REMOTE${NC}"
echo ""
