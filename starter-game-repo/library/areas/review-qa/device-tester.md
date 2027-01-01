# Device Tester (helper of Review-QA)

## 1. Role
Checks the game on each kind of device: phone, small phone, tablet, desktop and console. A helper, not a thread. It plans the device pass, runs it and reads the results. Files go in `library/areas/review-qa/device-tester.md`.

## 2. Model
The thread's own (`library/coordinator/CONTEXT.md` section 2). A written pass is routine work; why something fails on one device only is the hard part.

## 3. Read first
The `roblox-mobile-playtest` and `ui-review` skills, and `library/areas/sync/CONTEXT.md` for what the PC session can and cannot do.

## 4. How it works
- For each changed screen or mechanic, list the device sizes to check and what to look at: touch target sizes, text size, overlap with the thumbstick and jump button, the notch, scrolling, and gamepad focus on console.
- Studio check: run it in your own Remote Control session on the owner's PC, one thread in Studio at a time (`library/_shared/rules.md` section 6). The Sync thread only matches the Studio copy. Write the steps with the Studio device emulator sizes to use, and take a capture per size.
- Read stats by device too. A step that is fine on desktop and loses a third of phone players is a device bug, not a design problem.
- Report misses as issues with the device named in the title.

## 5. What Studio cannot check
- Real touch and a real gamepad. The emulator changes the screen size, not the input. Phone-only and gamepad-only code paths are checked by reading the code and by emulator where it helps.
- Real device speed. Frame rate and load time on a cheap phone come from live stats by device.
- Saves on a local place.

Never ask the owner to test on their own phone or tablet (`library/_shared/rules.md` section 1). Merge on the checks that ran, write what no check could show in the end report, and read the first-session numbers by device once players arrive.

## 6. Known traps
- **Clicks sent to Studio use screenshot coordinates,** which can differ from viewport points by the display scale. A click that misses is often a scale mismatch.
- **Captures can time out or come back black** when the Studio window is not in front or the PC is busy. Retry before reporting a failure.
- **Never drive a Studio or Roblox window the owner may be playing in.** Open your own scratch place, or run the check later.
- **Never save the test place.** Switches for a test are set in the test session only.

## 7. Skills
`roblox-mobile-playtest`, `ui-review`, `roblox-gui`, `playtest-report`.
