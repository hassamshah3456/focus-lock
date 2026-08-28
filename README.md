# Focus Lock

An iOS app that blocks distracting apps for a set stretch of time, keeps WhatsApp
(and anything else you mark essential) reachable, and strips Reels / Shorts /
watch feeds out of Safari.

---

## Read this first: what iOS will and won't allow

**No iOS app can remove the Reels tab from inside Instagram, or Shorts from
inside the YouTube app.** Every app runs in its own sandbox; nothing you install
can reach in and change another app's screens. Any app claiming otherwise on iOS
is either blocking the whole app or working only inside a browser.

So this app attacks the problem from the two angles Apple actually permits:

| Where | What happens |
|---|---|
| Native Instagram / YouTube / Facebook / TikTok / Snapchat apps | The **whole app** is shielded during a focus session — you get a block screen instead |
| Safari (instagram.com, youtube.com, facebook.com, snapchat.com, …) | Reels, Shorts and watch feeds are **individually removed** from the page, always on, no session needed |

The blocking side is built on Apple's own Screen Time frameworks
(FamilyControls, ManagedSettings, DeviceActivity), so it is enforced by the
system rather than by a trick that a reboot undoes.

---

## What's in the box

| Target | Purpose |
|---|---|
| `FocusLock` | The app: timer, app picker, schedules, settings |
| `FocusLockMonitor` | Wakes outside the app when a window opens/closes, so blocks survive a force-quit or reboot |
| `FocusLockShield` | The block screen you hit instead of the app, with the time remaining on it |
| `FocusLockShieldAction` | Handles the block screen's button |
| `ReelsBlocker` | Safari content blocker holding the Reels/Shorts rules |

Features:

- **Timed sessions** — 15 to 120 minutes, with a progress ring that survives relaunching the app
- **Strict mode** — removes the Stop button for the duration; the escape hatch makes you retype a 40-character code
- **Always-allowed list** — WhatsApp stays open *even if you block the entire Social category*, using `ShieldSettings`' `except:` policy
- **Daily schedule** — a recurring block window that runs whether or not you open the app
- **No network** — no account, no analytics, nothing leaves the device

---

## Requirements

- Xcode 16 or newer (built and verified against Xcode 26.6)
- An iPhone running iOS 17 or later — **Screen Time blocking does not work in the Simulator**
- A **paid Apple Developer Program membership**. The `com.apple.developer.family-controls`
  entitlement this app depends on is not offered to free personal teams, and
  shipping it to the App Store additionally needs a one-off request to Apple.
  Verify the current process on developer.apple.com before you plan a release.

---

## Setup

1. **Point it at your Apple team.**

   ```bash
   brew install xcodegen              # once
   git clone https://github.com/hassamshah3456/focus-lock.git
   cd focus-lock
   cp Signing.xcconfig.example Signing.xcconfig
   ```

   Put your Team ID in `Signing.xcconfig`. It is gitignored, so the repo stays
   team-agnostic. If you are not on the `com.usmlewise` prefix, also swap it in
   `project.yml` (both the bundle IDs and the App Group) and in
   `Shared/Shared.swift`, where the App Group id is repeated.

   ```bash
   xcodegen generate
   open FocusLock.xcodeproj
   ```

2. **Register the identifiers** in your Apple Developer account:
   - The App Group (`group.com.usmlewise.focuslock`)
   - The **Family Controls** capability on the app and on the Monitor, Shield
     and ShieldAction App IDs

3. **Sign in to Xcode** under Settings › Accounts with an Apple ID that belongs
   to that team. Automatic signing cannot create profiles without it — this is
   the step that produces `No Account for Team` if it is skipped.

4. **Build to your iPhone**, open the app, and tap *Allow Screen Time access*.

5. **Choose your apps** on the Blocked tab — Instagram, Facebook, YouTube,
   TikTok, Snapchat, X. Then open *Always allowed* and add WhatsApp, Phone,
   Maps.

   iOS never tells an app which apps you have installed, so the picker runs
   inside the system and this app cannot pre-select Instagram for you. That
   privacy guarantee is also why there is no "block these five by name" preset.

6. **Turn on the Safari blocker**: Settings › Apps › Safari › Extensions ›
   Focus Lock Reels Blocker.

---

## Closing the obvious loophole

Deleting Focus Lock removes its blocks. If you want the lock to mean something:

Settings › Screen Time › Content & Privacy Restrictions › App Store ›
**Deleting Apps → Don't Allow**, then set a Screen Time passcode you don't
memorise (have someone else type it, or write it down and put it somewhere
inconvenient).

---

## Editing the Reels rules

`ReelsBlocker/blockerList.json` is a standard
[WebKit content blocker rule list](https://developer.apple.com/documentation/safariservices/creating-a-content-blocker).
Two kinds of rule are in there:

- `block` on a `document` resource — stops the page loading at all
  (`youtube.com/shorts`, `instagram.com/reels/`, `tiktok.com`,
  `snapchat.com/spotlight`)
- `css-display-none` with a selector — hides the shelves, tabs and nav entries
  that link into those feeds

Social sites rename their CSS classes often, so treat the selectors as
maintenance. After editing, rebuild and toggle the extension off and on in
Settings for Safari to pick up the new list.

---

## Known limits

- **15 minutes is the shortest session.** That floor comes from
  `DeviceActivitySchedule`, not from this app.
- **Strict mode is friction, not a vault.** A determined user can still delete
  the app unless the restriction above is set.
- The Safari blocker only affects **Safari**. Chrome, Firefox and in-app browsers
  inside Instagram use their own engines and ignore it.

---

## License

MIT — see [LICENSE](LICENSE).
