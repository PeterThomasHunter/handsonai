#!/bin/bash
# Wrapper script for regil-briefing subagent
# Runs the subagent headless and logs output for troubleshooting
#
# Usage:
#   bash scripts/run-regil-briefing.sh           # standard daily briefing
#   bash scripts/run-regil-briefing.sh weekly     # weekly variant (14-day window)

PROJECT_DIR="/Users/ptj/_cursor-repos/handsonai"
LOG_DIR="$PROJECT_DIR/logs/scheduled"
mkdir -p "$LOG_DIR"

TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
LOG_FILE="$LOG_DIR/regil-briefing_$TIMESTAMP.log"

VARIANT="${1:-daily}"

echo "=== Regil Briefing ($VARIANT) ===" >> "$LOG_FILE"
echo "Started: $(date)" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# Change to the repo directory
cd "$PROJECT_DIR"

# Build the prompt based on variant
if [ "$VARIANT" = "weekly" ]; then
    PROMPT="Run my regil-briefing subagent. Use the weekly regil variant (14-day window, add trends section)."
else
    PROMPT="Run my regil-briefing subagent."
fi

# Run the subagent (using full path for launchd compatibility)
# --dangerously-skip-permissions allows headless operation with tool use
/opt/homebrew/bin/claude -p "$PROMPT" --dangerously-skip-permissions >> "$LOG_FILE" 2>&1

echo "" >> "$LOG_FILE"
echo "Finished: $(date)" >> "$LOG_FILE"
