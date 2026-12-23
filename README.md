# JINXSHIFT

**Job 01 · Rain Check · v2** — Pass the curse. Beat the city.

Kite has a red mark, two dash charges, and one train to catch. Transfer the mark to a drone while the turret is tracking. Its next shot breaks the lock. A shot already in flight stays on its original course.

![In-game view of Storm Lock from the browser build](docs/gameplay.jpg)

## Camera and art update

The loader displays the JINXSHIFT wordmark until the first menu frame has rendered. Drag with the left or middle mouse button to orbit Kite, then release to keep that angle. Movement follows the chosen camera heading. Hold C for a quick look behind without changing travel direction. Release C to return to the previous angle. V restores the course view and default distance.

The Rainport panorama surrounds the 3D city. The stage uses a stone material with rain rings, wet reflections and lamp highlights. The character combines a shaped hood, modelled clothing, an animated two-piece cloth scarf and a soft ground shadow.

[Loading screen](docs/loading.jpg) · [Rear view](docs/rear-view.jpg)

## First playable

One continuous 780 m mission in Godot 4.8 with 14 intermediate checkpoints. The browser build uses single-threaded WebAssembly and WebGL 2. The remaining campaign is outside this build.

| Section | What to try |
| --- | --- |
| Storm Lock | Get within 22 m of the drone. Press F when the target ring appears. At the broken roof, take the narrow left path or jump beside the mint wall and kick off. |
| Prize District | Hold Shift to duck under the prize lift's first punch. Try drawing a guard into the glove. Use the amber hook to cross the long gap. |
| Last Train | Watch the rails in Rush Hour. Move to the track without red pulses. Break the relay and lift motor, then enter the centre door. |

Jump over low red beams, slide under gold beams or take the marked side lane. A four-second transfer can end with a defensive parry. A clear, a zero-retry run and a successful slide under the first punch each earn a medal.

## Controls

| Input | Action |
| --- | --- |
| WASD or arrows | Move |
| Space | Jump, kick off a wall or release a hook |
| Shift | Dash. Hold on the ground to slide |
| F or right click | Pass the curse to the highlighted drone |
| J or left click | Katana combo |
| Q | Parry |
| E | Grapple the amber hook |
| Left or middle mouse drag | Orbit through 360° and tilt |
| Mouse wheel | Adjust camera distance |
| Hold C | Rear view |
| V | Reset view and zoom |
| Esc or P | Pause |
| Hold R for half a second | Retry from the latest checkpoint |

On touchscreens, play in landscape. Drag the left side to run, swipe empty space on the right to look, and use the labelled buttons. Hold REAR to check behind. Tap RESET for the course view. Two fingers can move and look together. Sound and motion settings are available in the title and pause menus. The game stores progress and a personal best locally. Browser storage can be temporary on local files or in private sessions.

## Build

Use the Godot 4.8 stable editor, matching web templates, and Python 3. Open this folder in Godot and press F5 to play locally. To build from the repository root, run the following commands in a POSIX shell.

```sh
godot --headless --editor --quit
godot --headless --script tests/route.gd
mkdir -p ../web
godot --headless --export-release Web ../web/index.html
python3 tools/standalone.py ../web ../Jinxshift.html
```

Open the generated single HTML file in a modern Chromium browser with hardware acceleration. The packer embeds the engine, game data, branded web loader, worklets and credits. For normal hosting, serve all files from the generated web directory together. To preview that folder locally, run `python3 -m http.server 8080 --directory ../web` and visit [localhost](http://localhost:8080). Compiled exports are generated outside the source tree.

## Verification and scope

The headless suite checks 28 conditions, including the shot commitment, wall kick, prize trap, train collision, parry timing, save restoration camera rotation, input gestures, rear-view release and an end-to-end run at 60 physics steps per second. The scripted clean run took 95.28 seconds of simulation time. This is one route through the mission. It does not measure first-time player duration or rendering performance.

The title uses separate illustrated key art. Chromium checks cover the loader, keyboard controls, mouse orbit and the landscape touch interface in emulation. Software WebGL rendering was slow on the test machine. Physical-device performance and full human playtesting remain open.

## Project map

- `game/run.gd` handles movement, checkpoints, strikes, curse transfer, turret tracking and trains.
- `game/city.gd` builds the route, danger zones and skyline.
- `game/kite.gd` and `game/kit.gd` build the rig and shared geometry.
- `game/hud.gd` handles the menus, controller overlays and touch input.
- `game/sound.gd` synthesizes effects and rain ambience.
- `tools/start.html` contains the web loader and embedded title font subset.
- `tests/route.gd` runs in isolation without writing player saves.

See [NOTICE.txt](NOTICE.txt) for Godot and dependency notices, and [art/OFL.txt](art/OFL.txt) for the Barlow Condensed font license.
