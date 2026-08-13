# BAR Replay Coach

BAR Replay Coach analyzes a Beyond All Reason replay and turns confirmed gameplay episodes into one focused goal for the player's next training match.

The current MVP follows a deliberately narrow path:

```mermaid
flowchart LR
    A[Replay] --> B[Telemetry and events]
    B --> C[Detectors]
    C --> D[Confirmed episodes]
    D --> E[Main problem]
    E --> F[Next training goal]
```

The report contains one main problem, up to three supporting episodes, a short explanation, and one training task. It does not provide live-match assistance or claim to identify the definitive cause of a loss.

## Current analysis coverage

Installation is not tied to a particular map, faction, or build order. The current detector profile, however, is deliberately calibrated for one explicit replay context:

- replay analysis only;
- one manually selected team;
- `Ravaged Remake v1.2`;
- Cortex where the first factory is a Cortex Bot Lab (`corlab`);
- sustained energy stalls, sustained first-factory idle time, and late first expansion;
- replay speed `1x`.

Unsupported maps, factions, factories, game modes, teams, or unavailable API data produce a neutral state instead of a guessed conclusion. The project is an experimental MVP; technical validation does not yet demonstrate that it improves player performance.

## Engineering highlights

- Replay-only operation is guarded by `Spring.IsReplay()`.
- The analyzed team is configured explicitly rather than inferred from the local player.
- BAR API access is isolated in a collector that validates unavailable or malformed values.
- Domain modules transform normalized observations into episodes, ranking, and a presentation-ready report.
- Timeline rewinds and team changes reset the current analysis instead of combining incompatible replay states.
- Ranking produces at most one primary issue and one matching training task.
- The production file list is centralized and used by the installation and removal scripts.
- Domain logic and adapter contracts have an autonomous Lua test suite, with a separate Recoil runtime test widget.

## Installation and usage

1. Follow the [installation guide](docs/INSTALLATION.md).
2. Set the `targetTeamID` of the player to analyze.
3. Open a replay and enable **BAR Replay Coach** in the Widget Selector (`F11`).
4. Watch the replay at `1x`, or run `/luaui replaycoach report` when you want the current report.
5. Carry the displayed training task into the next practice match.

Use `/luaui replaycoach hide` and `/luaui replaycoach show` to control the panel without stopping the analysis.

## Screenshot needed

The repository does not currently contain a verified screenshot of the report. After running the supported replay scenario, capture the final report panel with no personal player information and save it as:

```text
docs/images/replay-report.png
```

Place it below the analysis flow in this README. The image should show the main problem, supporting episodes, and next training goal; it should be a real runtime result, not a mockup.

## Development

The autonomous test suite requires Node.js, npm, and a Lua command compatible with Lua 5.1:

```powershell
npm.cmd install
npm.cmd run check
```

Runtime-sensitive Lua changes should also be checked inside Recoil with `tests/bar_runtime_test_widget.lua`.

## Project status

BAR Replay Coach is a constrained experimental tool, not an official Beyond All Reason component. Support for other maps, factions, factories, replay speeds, or a broader model of player performance is outside the current scope.

Contribution guidance is in [CONTRIBUTING.md](CONTRIBUTING.md). Security reports follow the [security policy](.github/SECURITY.md).

The project is distributed under the [GNU General Public License v2.0 or later](LICENSE). Beyond All Reason and Recoil Engine belong to their respective owners.
