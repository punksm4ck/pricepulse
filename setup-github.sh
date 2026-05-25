#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════
#  PricePulse — GitHub Setup Script
#  Run this once to move the project into its own folder,
#  initialize a git repo, and push it to GitHub.
#
#  Usage:
#    chmod +x setup-github.sh
#    ./setup-github.sh
# ═══════════════════════════════════════════════════════════════

set -e  # Exit immediately on any error

# ── COLORS ──────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

print_step() { echo -e "\n${CYAN}${BOLD}▶ $1${NC}"; }
print_ok()   { echo -e "  ${GREEN}✓ $1${NC}"; }
print_warn() { echo -e "  ${YELLOW}⚠ $1${NC}"; }
print_err()  { echo -e "  ${RED}✗ $1${NC}"; }

echo ""
echo -e "${BOLD}╔══════════════════════════════════════╗${NC}"
echo -e "${BOLD}║     PricePulse GitHub Setup          ║${NC}"
echo -e "${BOLD}╚══════════════════════════════════════╝${NC}"

# ── STEP 1: Check dependencies ──────────────────────────────
print_step "Checking dependencies"

if ! command -v git &>/dev/null; then
  print_err "git is not installed. Install it with: sudo apt install git"
  exit 1
fi
print_ok "git found: $(git --version)"

if ! command -v gh &>/dev/null; then
  print_warn "GitHub CLI (gh) not found — you'll need to create the repo manually."
  print_warn "Install it with: sudo apt install gh   OR   see https://cli.github.com"
  GH_AVAILABLE=false
else
  print_ok "GitHub CLI found: $(gh --version | head -1)"
  GH_AVAILABLE=true
fi

# ── STEP 2: Locate pricepulse.html ──────────────────────────
print_step "Locating pricepulse.html"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_HTML=""

# Check if it's right here (already in the repo folder)
if [[ -f "$SCRIPT_DIR/pricepulse.html" ]]; then
  SOURCE_HTML="$SCRIPT_DIR/pricepulse.html"
  print_ok "Found alongside this script: $SOURCE_HTML"
# Check ~/Scripts (original location)
elif [[ -f "$HOME/Scripts/pricepulse.html" ]]; then
  SOURCE_HTML="$HOME/Scripts/pricepulse.html"
  print_ok "Found in ~/Scripts/: $SOURCE_HTML"
# Check ~/Downloads
elif [[ -f "$HOME/Downloads/pricepulse.html" ]]; then
  SOURCE_HTML="$HOME/Downloads/pricepulse.html"
  print_ok "Found in ~/Downloads/: $SOURCE_HTML"
else
  print_err "Cannot find pricepulse.html."
  echo "  Please run this script from the same folder as pricepulse.html,"
  echo "  or move pricepulse.html to ~/Scripts/ or ~/Downloads/ first."
  exit 1
fi

# ── STEP 3: Create project folder ───────────────────────────
print_step "Creating project folder"

TARGET_DIR="$HOME/Projects/pricepulse"

if [[ -d "$TARGET_DIR" ]]; then
  print_warn "Folder already exists: $TARGET_DIR"
  read -p "  Overwrite / update it? [y/N]: " confirm
  if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    print_warn "Aborted. Edit TARGET_DIR in this script to use a different path."
    exit 0
  fi
else
  mkdir -p "$TARGET_DIR"
  print_ok "Created: $TARGET_DIR"
fi

# Create docs subfolder
mkdir -p "$TARGET_DIR/docs"
print_ok "Created: $TARGET_DIR/docs/"

# ── STEP 4: Copy all project files ──────────────────────────
print_step "Copying project files"

# Copy the main app
cp "$SOURCE_HTML" "$TARGET_DIR/pricepulse.html"
print_ok "Copied pricepulse.html"

# Copy all other project files (README, CHANGELOG, etc.) if they exist next to this script
for f in README.md CHANGELOG.md CONTRIBUTING.md LICENSE .gitignore; do
  if [[ -f "$SCRIPT_DIR/$f" ]]; then
    cp "$SCRIPT_DIR/$f" "$TARGET_DIR/$f"
    print_ok "Copied $f"
  fi
done

# Copy docs folder if it exists
if [[ -d "$SCRIPT_DIR/docs" ]]; then
  cp -r "$SCRIPT_DIR/docs/." "$TARGET_DIR/docs/"
  print_ok "Copied docs/"
fi

# ── STEP 5: Initialize git repo ─────────────────────────────
print_step "Initializing git repository"

cd "$TARGET_DIR"

if [[ -d ".git" ]]; then
  print_warn ".git already exists — skipping git init"
else
  git init
  print_ok "git init complete"
fi

# Configure git identity if not already set
if [[ -z "$(git config --global user.email)" ]]; then
  echo ""
  read -p "  Enter your GitHub email: " GIT_EMAIL
  read -p "  Enter your GitHub username: " GIT_USER
  git config --global user.email "$GIT_EMAIL"
  git config --global user.name "$GIT_USER"
  print_ok "Git identity configured"
else
  print_ok "Git identity: $(git config --global user.name) <$(git config --global user.email)>"
fi

# ── STEP 6: Stage and commit ────────────────────────────────
print_step "Staging and committing files"

git add .
git commit -m "🚀 Initial release — PricePulse v1.2.0

AI-powered price comparison across 12 major retailers.
Single-file HTML app, zero dependencies, Groq API backend.

Retailers: Amazon, Walmart, Target, eBay, AliExpress, Best Buy,
FB Marketplace, Craigslist, Costco, Newegg, Home Depot, Etsy

Features:
- Item + shipping total cost ranking
- Real deep-link search results per retailer
- Grid, list, and table views
- Price bar chart
- Retailer filter chips
- Free shipping filter
- Best Deal banner
- Groq llama-3.3-70b-versatile powered"

print_ok "Initial commit created"

# ── STEP 7: Create GitHub repo and push ─────────────────────
print_step "Creating GitHub repository"

if [[ "$GH_AVAILABLE" == true ]]; then
  # Check if gh is authenticated
  if ! gh auth status &>/dev/null; then
    echo ""
    print_warn "GitHub CLI is not authenticated. Running: gh auth login"
    gh auth login
  fi

  # Check if remote repo already exists
  GH_USER=$(gh api user --jq '.login' 2>/dev/null || echo "")
  if [[ -n "$GH_USER" ]]; then
    if gh repo view "$GH_USER/pricepulse" &>/dev/null 2>&1; then
      print_warn "GitHub repo $GH_USER/pricepulse already exists — skipping creation"
    else
      gh repo create pricepulse \
        --public \
        --description "AI-powered price comparison across 12 major retailers — sorted by total cost including shipping" \
        --source=. \
        --remote=origin \
        --push
      print_ok "GitHub repo created and pushed: https://github.com/$GH_USER/pricepulse"
    fi
  fi

  # If remote exists but wasn't just created, push to it
  if git remote get-url origin &>/dev/null; then
    git push -u origin main 2>/dev/null || git push -u origin master 2>/dev/null || true
    print_ok "Pushed to GitHub"
  fi

else
  # Manual instructions if gh CLI not available
  echo ""
  echo -e "  ${YELLOW}GitHub CLI not available. Complete the push manually:${NC}"
  echo ""
  echo "  1. Go to https://github.com/new"
  echo "  2. Repository name: pricepulse"
  echo "  3. Description: AI-powered price comparison across 12 major retailers"
  echo "  4. Set to Public, do NOT initialize with README"
  echo "  5. Click 'Create repository'"
  echo "  6. Then run these commands:"
  echo ""
  echo -e "     ${CYAN}cd $TARGET_DIR${NC}"
  echo -e "     ${CYAN}git remote add origin https://github.com/YOUR_USERNAME/pricepulse.git${NC}"
  echo -e "     ${CYAN}git branch -M main${NC}"
  echo -e "     ${CYAN}git push -u origin main${NC}"
  echo ""
fi

# ── DONE ────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}╔══════════════════════════════════════╗${NC}"
echo -e "${GREEN}${BOLD}║   ✓ PricePulse repo ready!           ║${NC}"
echo -e "${GREEN}${BOLD}╚══════════════════════════════════════╝${NC}"
echo ""
echo -e "  Project folder : ${CYAN}$TARGET_DIR${NC}"
echo -e "  Open app       : ${CYAN}xdg-open $TARGET_DIR/pricepulse.html${NC}"
echo ""
echo -e "  Future updates — after editing pricepulse.html:"
echo -e "    ${CYAN}cd $TARGET_DIR${NC}"
echo -e "    ${CYAN}git add pricepulse.html${NC}"
echo -e "    ${CYAN}git commit -m 'your change description'${NC}"
echo -e "    ${CYAN}git push${NC}"
echo ""
