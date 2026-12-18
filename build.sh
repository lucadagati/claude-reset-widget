#!/bin/bash
# Compila il widget. Usa l'SDK 15.5: quello predefinito (macOS 26.x) e' troppo nuovo per Swift 6.1.
set -e
cd "$(dirname "$0")"
SDK=/Library/Developer/CommandLineTools/SDKs/MacOSX15.5.sdk
[ -d "$SDK" ] || SDK=$(xcrun --show-sdk-path)
swiftc -O -sdk "$SDK" main.swift -o ClaudeResetWidget.new
mv ClaudeResetWidget.new ClaudeResetWidget
echo "compilato"
if [ "$1" = "--restart" ]; then
  # kickstart non basta dopo una ricompilazione: launchd rifiuta il binario nuovo; serve ricaricare il job
  PLIST="$HOME/Library/LaunchAgents/com.user.claudeResetWidget.plist"
  launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
  sleep 1
  launchctl bootstrap "gui/$(id -u)" "$PLIST"
  echo "riavviato"
fi
exit 0
