<p align="center"><img src=".github/assets/mac-notch-icon.svg" alt="Mac-notch icon" width="120"></p>

# Mac-notch

A customised build of [Atoll](https://github.com/Atoll-Labs/Atoll), the open-source macOS notch / Dynamic Island app. It keeps Atoll's features and reshapes the **Home tab** into something closer to a quick-access panel: your recent clipboard, live system stats, and a theme that follows macOS Light/Dark.

> This is a personal fork, not the official Atoll. Credit for the app goes to the Atoll and boring.notch authors. Licensed GPL v3, like upstream.

## What's different

| Change | Detail |
|---|---|
| **Clipboard on Home** | With the calendar turned off, Home shows your recent clipboard items. Click an item to copy it back. Hover highlights a row; resting rows have no box. |
| **Clipboard search** | Search field above the list. Typing filters, **Esc** clears, and the notch can still close afterwards. |
| **50-item history** | History size can be set to 50 (also added to the Settings picker). |
| **System stats strip** | CPU, RAM, GPU and SSD as percentages with bars. RAM follows Activity Monitor's *Memory Used* formula (app + wired + compressed). SSD is used share of the volume. It only samples while the notch is open. |
| **Quieter notch** | No battery indicator at the top and no microphone icon when idle (set by the build script's defaults). |
| **Shelf only on file drags** | The drag detector listens for `.fileURL`, so dragging text or images no longer pops the notch onto the Shelf tab. |
| **AirDrop tile** | Dropping a file on the AirDrop tile opens AirDrop's share picker. Nothing is sent until you pick a recipient. |
| **Real Light/Dark theme** | The open notch uses dynamic theme colours (`NotchTheme`) instead of colour inversion, so album art and thumbnails keep their real colours. The closed notch stays black to match the hardware notch. |
| **No hijacked shortcuts** | None of Atoll's global hotkeys have defaults any more (they used Cmd+Shift+P/C/A/H/I/T and Ctrl+`, which clash with VS Code and browsers). Set the ones you want in Settings > Shortcuts. Cmd+F1/F2 backlight keys are unchanged. |
| **Narrower, taller panel** | Open notch is 20% narrower than stock and 224 pt tall (stock 200). |
| **Softer base shadow** | The shadow was larger than the window's padding and got clipped into a hard edge. It's now smaller and the padding is bigger. |

## Verification status

Checked by hand on a MacBook with a notch, in both Light and Dark mode (Dark mode confirmed working by the maintainer):

- Clipboard on Home, click-to-copy, search filter, "No matches", Esc-clear, notch closing afterwards.
- Stats numbers compared with system values (RAM and SSD match; CPU and GPU are momentary samples).
- Home, Shelf and Timer tabs in Light mode, plus Dark mode.
- 6 open/close cycles from hover, no stuck states.

**Not verified yet:** dragging a file onto the AirDrop tile, filling the history to 50, and every tab other than Home, Shelf and Timer. Treat those as untested.

## Build and install

Requires macOS 14+, full Xcode, and Apple's Metal Toolchain (the script downloads it once).

```bash
bash ./build-my-atoll.command
```

The script:

1. Builds a Release app into `build/` (errors go to `build.log`).
2. Quits Atoll and moves the installed `/Applications/Atoll.app` to a timestamped backup in the parent folder.
3. Installs the new build and, on the first install only, seeds settings with `defaults write` (bundle id `com.Ebullioscopic.Atoll`): battery indicator, calendar and mic detection off; clipboard manager on with 50 items; AirDrop as quick-share provider; Sparkle auto-update off.
4. Launches Atoll.

Things to expect:

- The script signs with your first "Apple Development" identity if you have one, so macOS keeps Atoll's permissions across rebuilds. Without one it falls back to ad-hoc signing, and macOS asks for Bluetooth, Documents and similar permissions again after every rebuild.
- Each run leaves a backup. Delete old ones yourself when you're done with them.
- Edit the `defaults write` lines in the script if you want a different setup (for example, `showCalendar` back on).

## Where the changes are

- `DynamicIsland/components/Notch/NotchHomeView.swift`: Home clipboard, search and stats views.
- `DynamicIsland/components/Notch/NotchTheme.swift`: dynamic light/dark colours.
- `DynamicIsland/ContentView.swift`: notch background, shadow, drag detector.
- `DynamicIsland/sizing/matters.swift`: panel size and shadow padding.
- Colour swaps across the open-notch views (Notes, Timer, Calendar, Shelf, Stats, Header, music).

## Credits and license

- [Atoll](https://github.com/Atoll-Labs/Atoll) by its contributors, derived from [boring.notch](https://github.com/TheBoredTeam/boring.notch).
- Atoll is not affiliated with Apple. See `TRADEMARKS` and `NOTICE`.
- GNU General Public License v3.0, see `LICENSE`. This fork is distributed under the same terms, with modifications as listed above.
