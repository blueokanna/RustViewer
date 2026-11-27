on run {daemon_file, agent_file, user}

  set prefs_dir to "/Users/" & user & "/Library/Preferences/com.blue.RustViewer/"
  set prefs_toml to quoted form of (prefs_dir & "RustViewer.toml")
  set prefs2_toml to quoted form of (prefs_dir & "RustViewer2.toml")
  set root_prefs_dir to quoted form of "/var/root/Library/Preferences/com.blue.RustViewer/"

  set sh1 to "echo " & quoted form of daemon_file & " > /Library/LaunchDaemons/com.blue.RustViewer_service.plist && chown root:wheel /Library/LaunchDaemons/com.blue.RustViewer_service.plist;"

  set sh2 to "echo " & quoted form of agent_file & " > /Library/LaunchAgents/com.blue.RustViewer_server.plist && chown root:wheel /Library/LaunchAgents/com.blue.RustViewer_server.plist;"

  set sh3 to "if [ -f " & prefs_toml & " ] || [ -f " & prefs2_toml & " ]; then /usr/bin/install -d -m 700 " & root_prefs_dir & " || exit 1; fi;"

  set sh4 to "for prefs in " & prefs_toml & " " & prefs2_toml & "; do if [ -f \"$prefs\" ]; then /usr/bin/install -m 600 \"$prefs\" " & root_prefs_dir & " || exit 1; fi; done;"

  set sh5 to "launchctl bootout system/com.blue.RustViewer_service 2>/dev/null || launchctl unload -w /Library/LaunchDaemons/com.blue.RustViewer_service.plist 2>/dev/null || true; launchctl bootstrap system /Library/LaunchDaemons/com.blue.RustViewer_service.plist 2>/dev/null || launchctl load -w /Library/LaunchDaemons/com.blue.RustViewer_service.plist;"

  set sh to sh3 & sh4 & sh1 & sh2 & sh5

  do shell script sh with prompt "RustViewer wants to install the daemon and agent" with administrator privileges
end run
