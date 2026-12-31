# Render Farm

<p align="center">
  <img src=".github/readme/banner.webp" width="100%" alt="Render Farm. Make more. Learn faster. Videos, graphics and games, with your AI agent.">
</p>

**Render Farm** is a personal fork of [raea](https://github.com/shinyobjectz/raea) ("Render Anything Engine") by shinyobjectz. It makes videos, ads, motion graphics and games on your own computer. An AI agent does the editing, and you say what to change. The engine and its command are called `renderfarm`.

This copy lives at [https://github.com/jryebread/render-farm](https://github.com/jryebread/render-farm). It is for personal, non-competing use. It is not the upstream product, and it does not use upstream installers or websites.

Imported from upstream commit `549d8bea9462a7d19fd72e60992d7f06f7461ace` (v0.3.1).

The pictures below were drawn by the engine. The banner and speed chart in `.github/readme/` were redrawn from their source scenes with the Render Farm name.

## Build from source

Render Farm is built and run from this repository. There is no hosted installer for this fork.

It needs [Bun](https://bun.sh) 1.4.2 or newer, and FFmpeg. On Linux, also install the system sound libraries: `sudo apt install ffmpeg libasound2t64 libpipewire-0.3-0`.

```sh
git clone https://github.com/jryebread/render-farm.git
cd render-farm
bun install
bun sdk/cli.mjs help
```

To put `renderfarm` on your PATH from a checkout:

```sh
ln -sf "$PWD/sdk/bin/renderfarm" ~/.local/bin/renderfarm
```

Then ask for something:

> Cut these clips into a 15-second ad with captions. Try three openings, in 9:16 and 1:1.

Claude Code, Codex and other agents that can run a command learn how to use it from the skill that comes with it.

## Every version, in one place

<p align="center"><img src=".github/readme/app.webp" width="100%" alt="24 versions of an ad for a made-up drink in one grid: four openings, two lengths and three shapes, with one playing and a comment beside it"></p>

`renderfarm serve` opens your work in the browser.

- **Cut by the words.** renderfarm hears who says what. Your agent picks lines, not timecodes, and captions follow when the cut changes.
- **One cut, every version.** Openings, offers, lengths and sizes share it, so one change reaches them all.
- **Comment on the picture.** Pause, point and write. Your agent answers with what it was and what it is now.
- **See what works.** Find what the best posts in your field have in common, and put it in the next brief.

## Fast where campaigns are slow

<p align="center"><img src=".github/readme/speed.png" width="100%" alt="Making all 12 ads: 36.5 seconds, compared with Remotion at 12 minutes 8 seconds and HyperFrames at 14 minutes 22 seconds. Changing the price in all 12: 7.9 seconds, 12 minutes 9 and 13 minutes 33."></p>

Campaigns repeat themselves: the same footage under a different opening or price. Render Farm makes each part once and uses it in every ad that has it, so it draws 2,062 of the campaign's 12,084 frames. You don't set anything up.

These figures are from the upstream project's own measurements on an M5 Pro, comparing each tool's render command. A script made for one campaign could have the others share parts too.

## A film is code

<p align="center"><a href=".github/readme/flight.tsx"><img src=".github/readme/flight.webp" width="100%" alt="Pip, a black cat in flying goggles, winks and rolls a little red plane upside down through the clouds."></a></p>

Pip gives you a wink. Now watch the wingtips. As the plane rolls, the camera pulls back to keep them in frame. Both moves follow the same number, `progress`, which goes from 0 to 1 between frames 14 and 82.

```tsx
const progress = roll === "off" ? 0 : ramp(frame, 14, 82);
const wide = sin(PI * progress) ** 2;
camera.position.set(0, 2.3, 12.8 + 10 * wide);
plane.rotateX(-2 * PI * easeInOut(progress));
```

**Try it yourself.** Save [flight.tsx](.github/readme/flight.tsx). That one file draws everything from Pip's goggles to the clouds. Run these commands in the same folder to make the film above, then a second take that keeps the wink and skips the roll.

```sh
bun sdk/cli.mjs render flight.tsx flight.mp4 --in rays=on
bun sdk/cli.mjs render flight.tsx cruise.mp4 --in rays=on,roll=off
```

A scene can mix text, footage, sound and 3D using [Solid](https://www.solidjs.com) and [Three.js](https://threejs.org). Run `bun sdk/cli.mjs page flight.tsx` to see your changes as you save. Try changing the red paint to `#6236ff`.

<details>
<summary>Web pages, games and video export</summary>

- `bun sdk/cli.mjs page flight.tsx site` builds a website that plays the scene directly in the browser.
- Save [the sample game](sdk/help/game.tsx) as `game.tsx` and run `bun sdk/cli.mjs play game.tsx` to play it in a window.
- `bun sdk/cli.mjs render scene.tsx ad.mp4 --all` renders every version and size in a project.

Video export runs on your GPU without a browser. On Macs and on Linux with Intel graphics, video stays on the GPU from the source footage to the finished file. Other systems use FFmpeg, which takes longer.

</details>

### Real light, when you want it

Park the plane and look under the wheels. On the left, the floor is plain blue. On the right, the wheels cast soft shadows and the propeller reflects in the floor.

<p align="center"><img src=".github/readme/parked.webp" width="100%" alt="The same parked plane with the same camera and lights. Ray tracing on the right adds shadows and reflections of the wheels, wings and propeller on the blue floor."></p>

The camera, lights and materials stay put. The second command sets `rays: true` in [the same scene](.github/readme/flight.tsx), so renderfarm traces the light as it bounces between surfaces.

```sh
bun sdk/cli.mjs render flight.tsx standard.png --at 0:00 --in parked=yes
bun sdk/cli.mjs render flight.tsx traced.png   --at 0:00 --in parked=yes,rays=on
```

Ray tracing takes longer, so try a single frame before rendering a whole film. The [ray tracer](sdk/rays/rays.slang) is written in [Slang](https://shader-slang.org). The same source runs on the chip's own ray tracing where it has it, through Metal on a Mac and Vulkan on Windows and Linux, and on WebGPU everywhere else. Then a network from Intel's [Open Image Denoise](https://github.com/RenderKit/oidn), which comes with renderfarm and runs on any of them, cleans each frame.

## Use it with an agent, or in your product

For an agent that speaks MCP:

```sh
claude mcp add renderfarm -- bun sdk/cli.mjs mcp     # Claude Code
codex mcp add renderfarm -- bun sdk/cli.mjs mcp      # Codex
```

In your own product, call `renderfarm render` (or `bun sdk/cli.mjs render`). A scene can read its text, prices and sizes from a table, so one file makes them all. Approving, sharing and sending stay with a person.

## Work on it

```sh
bun install
bun run check          # the format, the types and every test
bun sdk/cli.mjs help   # the renderfarm command
```

It needs [Bun](https://bun.sh) and FFmpeg. [How renderfarm is made](sdk/README.md) says what's in each folder. Found something wrong? [Open an issue](https://github.com/jryebread/render-farm/issues) on this fork.

## Attribution and licence

Render Farm is derived from [raea](https://github.com/shinyobjectz/raea) by shinyobjectz. See [NOTICE](NOTICE).

The licence is [FSL-1.1-ALv2](LICENSE): use it for anything but a competing product, and each version becomes Apache 2.0 after two years. The LICENSE file and its copyright notice are kept intact. This fork is for personal, non-competing use.
