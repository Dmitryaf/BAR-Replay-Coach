# Install BAR Replay Coach

## Requirements

- Windows PowerShell 5.1 or PowerShell 7+
- Beyond All Reason

Replay analysis is designed for `Ravaged Remake v1.2` with Cortex and a Cortex Bot Lab (`corlab`) as the first factory. Other scenarios produce the `unsupported` state without a coaching conclusion.

In the BAR launcher, select **Open install directory**. Pass that directory to `-BarDataDir`.

## Install or update

Run from the repository root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass `
  -File ".\scripts\install.ps1" `
  -BarDataDir "C:\path\to\Beyond-All-Reason"
```

Running the command again updates BAR Replay Coach and removes only known obsolete files from earlier versions. Other user widgets and unknown files are preserved.

## Select a player

Create `LuaUI/Config/bar_replay_coach.lua` in the BAR data directory:

```lua
return {
    targetTeamID = 0,
}
```

Replace `0` with the player's `teamID`. If the team is not selected or unavailable, the panel lists available entries as `teamID=player`. Reload LuaUI or reopen the replay after changing the file.

## Generate a report

1. Open a replay and keep playback speed at `1x`.
2. Enable **BAR Replay Coach** in the Widget Selector (`F11`).
3. Confirm the selected player and the `analyzing` state.
4. Watch the replay to the end or run `/luaui replaycoach report`.
5. Record the suggested goal before leaving the replay.

A short copy of the report is written to `infolog.txt`. Use `/luaui replaycoach hide` and `/luaui replaycoach show` to control the panel without stopping analysis.

## Uninstall

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass `
  -File ".\scripts\uninstall.ps1" `
  -BarDataDir "C:\path\to\Beyond-All-Reason"
```

The script removes only files owned by BAR Replay Coach and preserves `LuaUI/Config/bar_replay_coach.lua`.

## Manual installation

If the script cannot run, copy the widget and runtime modules listed in `scripts/production-files.psd1` to the BAR `LuaUI/Widgets` and `LuaUI/Include/bar_replay_coach` directories. The manifest is the authoritative list of installed files.

## Troubleshooting

- `unsupported_mode`: a live match is open instead of a replay.
- `team_not_selected`: create the configuration file and select a team from the panel list.
- `team_unavailable`: the configured team is missing or is Gaia.
- `unsupported`: the replay does not match the supported scenario. The widget is installed correctly but will not produce a coaching conclusion.
- `temporarily_unavailable`: required BAR data is temporarily unavailable.
- If the report does not appear automatically, run `/luaui replaycoach report` before closing the replay.
