# Jolla Store listing: Horizon

In the order of the Harbour form. Text fields are plain text.

## Title (7/30)

Horizon

## Description (DRAFT, the author edits)

A spirit level and angle meter for your phone, ported from the AsteroidOS smartwatch app.

Lay the phone flat for Scale mode: a bubble shows the tilt on both axes, with the angles in degrees. Lock an axis to measure along one edge, tap Freeze to hold the reading, and tap Range to switch the scale between ±30° and ±5° for fine work.

Tilt the phone towards you for Horizon mode: hold it upright and the back camera's picture becomes the background behind the horizon line, so you can lay it against the real world, a picture frame or a shelf. Lay it down again and you are back in Scale mode.

The home screen cover shows both angles. The screen stays on while the app is in front.

The app asks for camera access for the Horizon view; on SailfishOS that permission also includes the motion sensors the level reads. While the app is open the camera keeps running so the switch is instant, which pauses other audio playback; close Horizon to get it back.

Open source (GPL-3.0): github.com/moWerk/asteroid-horizon
The SailfishOS port was written with an AI assistant, directed and tested by the author. Details in the repository.

## Summary (DRAFT)

Spirit level and angle meter with lockable axes, and a camera view to level against the real world.

## Recent changes (DRAFT)

First release in the Jolla Store.

## Category

Utilities

## Binaries

The store build, not the GitHub release asset (that one also sets the brightness, which the
store refuses): /srv/build/sailfish-sdk/out/keep/horizon-store-1.4.0/harbour-asteroid-horizon-1.4.0-1.noarch.rpm
(built with `mb2 -t SailfishOS-5.1.0.11-aarch64 build -- --with store` from sfos-v1.4.0;
passed rpmvalidation on the SailfishOS-5.1.0.11-aarch64 target, 2026-12-17)

## Device type

Phone (tested on the Jolla Phone 2026)

## Icon (172x172 png)

https://raw.githubusercontent.com/moWerk/asteroid-horizon/sailfishos/store/icon-172x172.png

## Screenshots (1 to 3, at least 1080 px wide)

1. https://raw.githubusercontent.com/moWerk/asteroid-horizon/sailfishos/store/screenshot-scale-1080x2378.jpg
2. https://raw.githubusercontent.com/moWerk/asteroid-horizon/sailfishos/store/screenshot-fine-1080x2378.jpg
3. https://raw.githubusercontent.com/moWerk/asteroid-horizon/sailfishos/store/screenshot-horizon-1080x2378.jpg

Taken by the author on the Jolla Phone 2026 (1032 x 2272, 2026-12-17): Scale mode at ±30°,
Scale mode at ±5° with one axis near level, Horizon mode over the camera picture. Scaled by
1.047 to the 1080 px width the form asks for.

## Cover image (1080x540)

https://raw.githubusercontent.com/moWerk/asteroid-horizon/sailfishos/store/cover-1080x540.jpg

The author's choice: a crop of the first screenshot, the scale with the bubble.
