# Platforms and Performance

Status: Proposed unless a line says otherwise.

## Platform Requirements

Checked 27-28 Dec 2026 from the linked pages or search results; recheck before release.

### Android
- OpenJDK 17, Android SDK platform 36, build-tools 36.1.0 and the NDK listed in the [Godot guide](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html).
- Target [API 36 or higher](https://support.google.com/googleplay/android-developer/answer/11926878) for new apps.
- Minimum: Godot 4.8 lists [Android 7.0](https://docs.godotengine.org/en/4.8/about/system_requirements.html) for Compatibility exports (API 24). Keep the engine default and confirm it in Phase 1.
- [16 KB page size](https://developer.android.com/guide/practices/page-sizes): apps targeting Android 15 or higher must support it on 64-bit devices; the page also warns that from 1 February 2027 non-compliant updates cannot be released. Run `zipalign -c -P 16 -v 4` on the APK.
- APK for testing, AAB for Play; arm64-v8a required, armeabi-v7a if tested.
- Permissions: VIBRATE only. Internet off.
- Portrait, safe areas, back handling, pause on background, restore after process death.
- Release keystore kept outside the repository with two backups.

### Google Play
- [US$25 one-time fee](https://support.google.com/googleplay/android-developer/answer/6112435), so publishing is not zero cost. Account holder must be 18 or older.
- New personal accounts: [12 testers for 14 continuous days](https://support.google.com/googleplay/android-developer/answer/14151465).
- Privacy policy and [Data safety form](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en), required even when nothing is collected; content rating; identity and device verification.
- [Store text limits](https://support.google.com/googleplay/android-developer/answer/113469): name 30, short description 80, full description 4,000 characters.

### Large screens and back navigation
- Android 16 ignores portrait locks on screens of smallest width 600 dp or more, but [games are exempt](https://developer.android.com/develop/adaptive-apps/guides/app-orientation-aspect-ratio-resizability) when declared with `android:appCategory`. Confirm the exported manifest declares a game.
- Android 16 draws apps edge to edge; use safe-area insets.
- With target 36, predictive back is on and `onBackPressed` is no longer called. Whether Godot 4.8 delivers `NOTIFICATION_WM_GO_BACK_REQUEST` correctly here is **not verified** and is an early device test (T-48).

### Developing with only an Android phone
| Option | What it can do | Limits | Cost |
|---|---|---|---|
| [Godot 4.8 Android editor](https://godotengine.org/download/android/) | edit, run, export a debug APK from prebuilt templates | experimental; interface not adapted to touch; keyboard and mouse strongly recommended; no C# | free |
| Editor plus [Android Build Environment app](https://docs.godotengine.org/en/stable/tutorials/export/android_gradle_build.html) | Gradle builds, so an AAB for Play, without a PC (since 4.6) | second app, large downloads, storage and RAM; untested for this project | free |
| Hosted Linux CI | headless tests and builds | needs a repository, which is not authorised now (C-08, C-16); free limits not checked | may be free |
| Borrowed or cloud desktop | full toolchain | availability, not guaranteed free | unknown |

Proposed workflow: develop and export in the Android editor with a Bluetooth or USB keyboard and mouse; add GABE before release. Not yet tried. Open points: how to run tests without a command line (C-16), creating and backing up the release keystore on the phone, and running `zipalign` checks there.

### PC (after Android)
Windows export, mouse and keyboard, resizable window from 800x600, centred portrait-friendly layout, same rules and save schema.

## Project and Export Settings

Pin the exact Godot patch (4.8 stable was released 10 December 2026) and record the build tools used in Phase 0. Set in Phase 1 and verify each name in the Godot 4.8 editor.

| Setting | Value |
|---|---|
| Renderer (all platforms) | Compatibility |
| Base viewport | 360 x 800 |
| Stretch mode / aspect | canvas_items / expand |
| Orientation | portrait |
| application/config/quit_on_go_back | false |
| Back handling | NOTIFICATION_WM_GO_BACK_REQUEST |
| Pause handling | NOTIFICATION_APPLICATION_PAUSED |
| Emulate mouse from touch | off for the board input path, so one tap is one event |
| Typed GDScript warnings | untyped declaration = error |

### Android export preset
Package `com.jayaprakashsahu.arrowloom` (change before first release if the name changes), version code 1, version name 1.0.0, arm64-v8a, app category game, permissions VIBRATE only (confirm from the exported APK), Internet off, user data backup off, AAB for release.

Test predictive back on an Android 16 device; this is not yet verified.

### Git ignore
`.godot/`, `export/`, `*.keystore`, `*.jks`, `export_credentials.cfg`, `*token*`.

## Performance

Targets only. Nothing has been measured in Godot or on a phone; model timings are not evidence.

Proposed reference device: the oldest phone available, ideally 3 GB RAM or less; record model and Android version. Release build, unplugged, battery saver off.

| Measure | Pass | Method | Condition | Runs |
|---|---|---|---|---|
| Frame rate during exits, capacity board | 95% of frames at or under 16.7 ms | Godot frame-time log | warm | 3 runs of 60 s |
| Tap to visible response | 95th percentile under 100 ms | 120 fps or faster video, frames counted | warm | 30 taps |
| Level load and validation | 95th percentile under 500 ms | timestamps in app | cold and warm, separately | 20 each |
| Daily generation | maximum under 2 s | timestamps | cold start, 20 fixed dates including one needing a later seed | 20 |
| Memory | peak under 200 MB | `adb shell dumpsys meminfo`, or Android developer options | after 50 level loads | 3 |
| Growth | under 10 MB between load 10 and 50 (proposed meaning of "none") | same | warm | 3 |
| Download size | under 60 MB | Play Console size report | release AAB | 1 |

### Stability gates
| Gate | Pass |
|---|---|
| Closed test | no unresolved crash or ANR reported by testers or the pre-launch report (proposed) |
| After release | user-perceived crash rate under 1.09% and ANR rate under 0.47%, Play's [bad-behaviour thresholds](https://developer.android.com/google/play/vitals); investigate at half those values (proposed) |

Methods: redraw only changed arrows, bucket hit testing, no per-frame scripts while idle, few textures. No pooling until profiling shows a need.
