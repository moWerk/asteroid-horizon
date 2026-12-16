# Review and architecture hints: Horizon for SailfishOS

For anyone reviewing the `sailfishos` branch: where the code comes from, how it is laid out, what is worth reading and what is boilerplate.

## Where the code comes from

The app is the AsteroidOS watch app on `main`. This branch forks from it at `3339b36`, and its commits are the SailfishOS port. The reliable view of what the port changed:

    git diff 3339b36 sailfishos -- qml src rpm '*.pro' '*.desktop'

Since the 1.3.0 rewrite the QML carries no `SailfishOS:` markers; the whole branch is the port. Each commit message says what changed, why, and what was not checked, and ends with an LLMGD line grading it.

Up to 1.2.0 the watch QML ran inside a Silica page through small stand-ins for the AsteroidOS controls; 1.3.0 replaced them with Silica's own components.

The port was written by an LLM (Claude), directed and tested by the author, who has not read the code. Everything here is a prototype until a reviewer owns it. That is the point of this file.

## Architecture

- `qml/harbour-asteroid-horizon.qml`: the Silica `ApplicationWindow` and the cover (both angles).
- `qml/pages/LevelPage.qml` (about 530 lines): a Silica `Page`. Accelerometer smoothing, pitch and roll, the user zero, freeze, the axis locks, the range, horizon mode (on above 60° of pitch, off within 20° of flat: `horizonEnterDeg`, `horizonExitDeg`), the display kept on, and the camera view: a `Camera` and a `VideoOutput` that fade in over the ambience in horizon mode.
- `qml/pages/Brightness.qml`: full brightness while the app runs, restored on close (`org.nemomobile.systemsettings`); replaced by `store/Brightness.qml` in the Jolla Store build.
- Packaging: pure QML, no binary. `Exec=sailfish-qml harbour-asteroid-horizon` (package `libsailfishapp-launcher`), the `.pro` is `TEMPLATE = aux` with plain `INSTALLS`, and the spec is `BuildArch: noarch` with an xz payload (rpm 4.14 on SailfishOS 3.4 can not unpack the zstd of newer SDKs).

## Read these first

1. `LevelPage.qml`, the angle maths (`pitch`, `roll`, `horizonRoll`) and the smoothing factor.
2. The camera in `LevelPage.qml`. It runs whenever the app is active, so the switch to horizon mode is instant; it is unloaded in the background. The `VideoOutput` uses no rotation, matching the stock camera app (`/usr/share/jolla-camera/camera.qml`).

## Skim

Packaging.

- The X and Y tick `Repeater`s and the two lock `IconButton`s in `LevelPage.qml` are mirror copies of each other; folding them was left for a time the file is touched anyway.

## Worth questioning

- While the camera runs, SailfishOS pauses other audio (music in the browser, for example), even when the picture is not shown. The cost of instant switching is noted in the release text.
- The brightness is restored only on a clean exit (`Component.onDestruction`, as in Pulsar); a killed app leaves it at maximum. Restoring it whenever the app leaves the screen would change what the user sees, so it waits for the author's decision. `org.nemomobile.systemsettings` is refused by the Jolla Store, so the store build (`mb2 build -- --with store`) installs `store/Brightness.qml`, an empty item, in place of `qml/pages/Brightness.qml` and drops the systemsettings requirement.
- No i18n yet: the six texts (Horizon, Scale, Freeze, Range and the two mode hints) are plain strings, and the `.pro` has no translation build.
- Permissions: `Sensors;Camera`. Camera alone would cover the sensors, and the Jolla Store refuses Sensors; dropping it needs a sandboxed check on a phone that the accelerometer still reads.

## How it was tested

The author used both modes of 1.3.0 on a Jolla C2 (SailfishOS 5.1), set the layout there and recorded the tilt data the switching rule is based on; 1.3.0 was not checked on the Jolla Tablet (4.6) or the Jolla 1 (3.4). 1.2.0, the same app with the watch interface, was installed and started without QML warnings on all three. The checks of each version are in its commit message and README section.

`tests/test_static.py` reads the sources without building: qmllint, the Qt 5.6 syntax traps, licence headers, the packaging names and the README's install line against the spec. Run it with `python3 -m pytest -q tests/`.
