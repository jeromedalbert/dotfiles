on run argv
  set targetTTY to item 1 of argv
  tell application id "com.googlecode.iterm2"
    if targetTTY is not "" then
      try
        if (tty of current session of current window) is targetTTY then
          return "already selected"
        end if
      end try
      repeat with aWindow in windows
        repeat with aTab in tabs of aWindow
          repeat with aSession in sessions of aTab
            if (tty of aSession) is targetTTY then
              select aTab
              select aWindow
              activate
              return "focused " & targetTTY
            end if
          end repeat
        end repeat
      end repeat
    end if
    activate
    return "activated iTerm2"
  end tell
end run
