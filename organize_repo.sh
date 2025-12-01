#!/usr/bin/env bash
# macOS-compatible repo organizer for Arduino ESP8266 projects

set -e

PROJECT_NAME="door_alarm_ss49e"
DRYRUN=false
GIT_COMMIT=false
MOVE_INTO_PROJECT=false

# --- Parse flags ---
while getopts "n:dcph" opt; do
  case ${opt} in
    n) PROJECT_NAME="${OPTARG}" ;;
    d) DRYRUN=true ;;
    c) GIT_COMMIT=true ;;
    p) MOVE_INTO_PROJECT=true ;;
    h)
      echo "Usage:"
      echo "  ./organize_repo.sh            # default project folder name"
      echo "  ./organize_repo.sh -n NAME    # custom project folder"
      echo "  ./organize_repo.sh -d         # dry run"
      echo "  ./organize_repo.sh -c         # git add+commit"
      echo "  ./organize_repo.sh -p         # move README.md into project 
folder"
      exit 0
      ;;
  esac
done

run() {
  if [ "$DRYRUN" = true ]; then
    echo "[DRYRUN] $*"
  else
    echo "[RUN] $*"
    eval "$@"
  fi
}

echo "Repository root: $(pwd)"
echo "Project name: $PROJECT_NAME"
echo

PROJECT_DIR="projects/${PROJECT_NAME}"
DOCS_DIR="docs"
DIAGRAMS_DIR="${DOCS_DIR}/diagrams"

run "mkdir -p \"$PROJECT_DIR\""
run "mkdir -p \"$DIAGRAMS_DIR\""

# --- Find .ino file (macOS-safe) ---
echo "Searching for .ino files..."
INO_FILES=$(find . -maxdepth 1 -type f -name "*.ino")

if [ -z "$INO_FILES" ]; then
  # try one level deeper
  INO_FILES=$(find . -maxdepth 2 -type f -name "*.ino")
fi

if [ -z "$INO_FILES" ]; then
  echo "No .ino files found."
else
  echo "Found:"
  echo "$INO_FILES"
  FIRST_INO=$(echo "$INO_FILES" | head -n 1)
  DEST_INO="${PROJECT_DIR}/$(basename "$FIRST_INO")"
  run "mv \"$FIRST_INO\" \"$DEST_INO\""
fi

# --- README.md handling ---
if [ -f "README.md" ]; then
  if [ "$MOVE_INTO_PROJECT" = true ]; then
    run "mv README.md \"$PROJECT_DIR/README.md\""
  else
    echo "Leaving README.md in repo root."
  fi
else
  echo "Creating README.md inside project folder..."
  run "printf \"# %s\n\nESP8266 project folder.\n\" \"$PROJECT_NAME\" > 
\"$PROJECT_DIR/README.md\""
fi

# --- Move image diagrams ---
IMAGES=$(ls *.png *.jpg *.jpeg *.svg 2>/dev/null || true)
if [ ! -z "$IMAGES" ]; then
  for img in $IMAGES; do
    run "mv \"$img\" \"$DIAGRAMS_DIR/\""
  done
else
  echo "No images found to move."
fi

# --- Create notes.md ---
if [ ! -f "$PROJECT_DIR/notes.md" ]; then
  run "printf \"# Notes for %s\n\" \"$PROJECT_NAME\" > 
\"$PROJECT_DIR/notes.md\""
fi

# --- Git commit (optional) ---
if [ "$GIT_COMMIT" = true ]; then
  run "git add -A"
  run "git commit -m \"Organized repo structure\" || true"
fi

echo "Done."

