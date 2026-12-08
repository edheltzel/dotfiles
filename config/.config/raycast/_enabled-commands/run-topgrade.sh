#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Run Topgrade
# @raycast.mode fullOutput

# Optional parameters:
# @raycast.icon 🤖
# @raycast.packageName Terminal Utilities
# @raycast.needsConfirmation false

# Documentation:
# @raycast.description Update all packages
# @raycast.author edheltzel
# @raycast.authorURL https://raycast.com/edheltzel

osascript -e 'tell application "System Events" to keystroke "t" using {shift down,control down, option down, command down}'
sleep 1
osascript -e 'tell application "System Events" to keystroke "t" using {command down}'
osascript -e 'tell application "System Events" to keystroke "topgrade"'
osascript -e 'tell application "System Events" to key code 36'
