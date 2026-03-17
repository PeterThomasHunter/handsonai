#!/bin/bash
# Install a macOS launchd plist to run the regil-briefing agent
# every weekday morning at 6:00 AM local time.
#
# Usage: bash scripts/setup-regil-schedule.sh
#
# To change the time, edit the Hour/Minute values in the plist below.
# To run on weekends too, remove the Weekday entries.

LABEL="com.ptj.regil-briefing"
PLIST_PATH="$HOME/Library/LaunchAgents/$LABEL.plist"
SCRIPT_PATH="/Users/ptj/_cursor-repos/handsonai/scripts/run-regil-briefing.sh"
LOG_DIR="/Users/ptj/_cursor-repos/handsonai/logs/scheduled"

mkdir -p "$LOG_DIR"

# Unload existing plist if present
if launchctl list "$LABEL" &>/dev/null; then
    echo "Unloading existing schedule..."
    launchctl unload "$PLIST_PATH" 2>/dev/null
fi

cat > "$PLIST_PATH" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.ptj.regil-briefing</string>

    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>/Users/ptj/_cursor-repos/handsonai/scripts/run-regil-briefing.sh</string>
    </array>

    <!-- Run at 6:00 AM on weekdays (Mon=1 through Fri=5) -->
    <key>StartCalendarInterval</key>
    <array>
        <dict>
            <key>Weekday</key>
            <integer>1</integer>
            <key>Hour</key>
            <integer>6</integer>
            <key>Minute</key>
            <integer>0</integer>
        </dict>
        <dict>
            <key>Weekday</key>
            <integer>2</integer>
            <key>Hour</key>
            <integer>6</integer>
            <key>Minute</key>
            <integer>0</integer>
        </dict>
        <dict>
            <key>Weekday</key>
            <integer>3</integer>
            <key>Hour</key>
            <integer>6</integer>
            <key>Minute</key>
            <integer>0</integer>
        </dict>
        <dict>
            <key>Weekday</key>
            <integer>4</integer>
            <key>Hour</key>
            <integer>6</integer>
            <key>Minute</key>
            <integer>0</integer>
        </dict>
        <dict>
            <key>Weekday</key>
            <integer>5</integer>
            <key>Hour</key>
            <integer>6</integer>
            <key>Minute</key>
            <integer>0</integer>
        </dict>
    </array>

    <key>WorkingDirectory</key>
    <string>/Users/ptj/_cursor-repos/handsonai</string>

    <key>StandardOutPath</key>
    <string>/Users/ptj/_cursor-repos/handsonai/logs/scheduled/launchd-regil-briefing.out.log</string>

    <key>StandardErrorPath</key>
    <string>/Users/ptj/_cursor-repos/handsonai/logs/scheduled/launchd-regil-briefing.err.log</string>
</dict>
</plist>
EOF

echo "Installed plist at: $PLIST_PATH"

# Make the runner script executable
chmod +x "$SCRIPT_PATH"

# Load the plist
launchctl load "$PLIST_PATH"
echo "Schedule loaded — Regil will run at 6:00 AM Mon-Fri."
echo ""
echo "Verify with:"
echo "  launchctl list | grep regil"
echo ""
echo "To test manually:"
echo "  bash scripts/run-regil-briefing.sh"
echo ""
echo "To change the time, edit: $PLIST_PATH"
echo "Then: launchctl unload '$PLIST_PATH' && launchctl load '$PLIST_PATH'"
