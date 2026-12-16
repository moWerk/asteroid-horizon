# Changelog

What each SailfishOS version of Horizon brought, newest first. The
AsteroidOS watch app it was ported from is on the `main` branch; the
`sailfishos` branch is the port. Tags are `sfos-v<version>`; versions
without a tag were not released.

## 1.4.0 (2026-12-17, sfos-v1.4.0)

- The app asks only for camera access: the Camera permission includes the
  motion sensors, and Sensors is not allowed in the Jolla Store.
- A Jolla Store build (`mb2 build -- --with store`) without the brightness
  control, which the store does not allow; it installs `store/Brightness.qml`,
  an empty item, in place of `qml/pages/Brightness.qml`. The GitHub build
  still raises the brightness while the app runs.

Under the hood:
- The horizon mode thresholds (on above 60°, off within 20° of flat) are
  named properties; the camera no longer logs every status change.
- `tests/test_static.py`: qmllint, the Qt 5.6 syntax traps, licence
  headers, packaging names and the README's install line against the
  spec (`python3 -m pytest -q tests/`).
- README Credits section, this changelog, the review hints and the 1.1.0
  note on leaving horizon mode brought up to date.

## 1.3.0 (2026-10-17, not tagged)

- A SailfishOS page with Silica's own controls instead of the watch
  interface: the ambience shows through, a page header names the mode,
  a hint says how to switch. Freeze and Range are large tap areas above
  and below the scale; the axis locks are the theme's lock icon.
  Prompted by forum user nthn; layout set by the author.
- Horizon mode ends only within 20° of lying flat, no longer when the
  forward tilt drops below 50°, which also happened when the upright
  phone was rolled sideways (from the author's recording on a C2).
- The cover shows both angles; the accelerometer runs only while the app
  or its cover is on screen.
- Fixed: the ±30° range set a ±20° scale; no more debug line per reading.

## 1.2.0 (2026-10-06, sfos-v1.2.0)

- Pure QML: the system's `sailfish-qml` launcher runs the app, so one
  `noarch` package serves aarch64, 32 bit ARM and x86, SailfishOS 3.4 to
  5.1. Suggested by app developer poetaster.
- xz payload, because rpm on SailfishOS 3.4 cannot unpack zstd.

## 1.1.0 (2026-10-06, not tagged)

- In horizon mode the back camera's picture is the background behind the
  horizon line. The app asks for the Camera permission.

## 1.0.1 (2026-10-05, sfos-v1.0.1)

- Round launcher icon.

## 1.0.0 (2026-10-05, sfos-v1.0.0)

- First SailfishOS build: the watch QML with versioned imports for
  Qt 5.6, stand-ins for the AsteroidOS controls, a live cover, the
  brightness raised to maximum while the app runs; asks once for the
  Sensors permission.
