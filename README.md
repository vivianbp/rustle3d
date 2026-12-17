<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/brand/logo-dark.svg">
    <img src="assets/brand/logo.svg" alt="Rustle3D" height="72">
  </picture>
</p>

<h1 align="center">Rustle3D: free, open-source 3D clothing design software</h1>

<p align="center">
  Draft sewing patterns in 2D, sew them, and watch the garment drape and move on a lifelike body,<br>
  with a cloth simulation that runs in real time. For Windows, macOS and Linux. Written in Rust.
</p>

<p align="center">
  <a href="https://github.com/jbm-home/rustle3d/releases/latest/download/Rustle3D-windows-x64-setup.exe"><img alt="Download for Windows" src="https://img.shields.io/badge/Download-Windows-0078D4?style=for-the-badge"></a>
  <a href="https://github.com/jbm-home/rustle3d/releases/latest/download/Rustle3D-macos-universal.dmg"><img alt="Download for macOS" src="https://img.shields.io/badge/Download-macOS-555555?style=for-the-badge"></a>
  <a href="https://github.com/jbm-home/rustle3d/releases/latest/download/Rustle3D-linux-x64.tar.gz"><img alt="Download for Linux" src="https://img.shields.io/badge/Download-Linux-E95420?style=for-the-badge"></a>
  <a href="https://www.youtube.com/@Jbm3D"><img alt="Watch the videos on YouTube" src="https://img.shields.io/badge/Watch-the%20videos-FF0000?style=for-the-badge&logo=youtube&logoColor=white"></a>
</p>

<p align="center">
  <a href="LICENSE"><img alt="License: GPL-3.0-or-later" src="https://img.shields.io/badge/license-GPL--3.0--or--later-blue"></a>
  <img alt="Platforms: Windows, macOS, Linux" src="https://img.shields.io/badge/platforms-Windows%20%7C%20macOS%20%7C%20Linux-lightgrey">
  <img alt="Rust stable" src="https://img.shields.io/badge/rust-stable-orange">
  <a href="https://app.rustle3d.com"><img alt="Website: app.rustle3d.com" src="https://img.shields.io/badge/website-app.rustle3d.com-7C5CFF"></a>
</p>

---

<p align="center">
  <a href="https://youtu.be/1J_dA7AA-EY"><img src="assets/screenshots/walk-dress.webp" alt="An avatar walking in a long, asymmetric green silk dress that sways with each step, in Rustle3D's 3D view" height="330"></a>
  <img src="assets/screenshots/prom-walk.webp" alt="Studio photo rendered in Rustle3D: an avatar walking in a sleeveless pink top and layered sheer circle skirts that swing out with the step" height="330">
  <img src="assets/screenshots/wrap-top.webp" alt="Studio photo rendered in Rustle3D of an avatar in a yellow sleeveless wrap top and navy cropped trousers with a fly" height="330">
  <br><em>Filmed in the app's 3D view, then two studio photos rendered by the app. Nothing retouched.</em>
</p>

Rustle3D is a free 3D fashion design app. You draw the sewing pattern
in 2D, sew the pieces together, and watch the garment drape on a body
in 3D. Change a seam, a measurement or the fabric, and the garment on
the avatar follows. Make the avatar walk and the skirt swings with the
step; when it looks right, print the pattern at full size or take a
studio photo.

It covers the core workflow of professional 3D fashion tools (pattern
making, virtual sewing, cloth simulation, fitting, grading, tech packs
and photorealistic renders) with a simpler, more approachable
interface. No account, no subscription: download it and start from a
template drafted to your measurements.

- [From pattern to photo](#from-pattern-to-photo)
- [Videos](#videos)
- [Who is it for](#who-is-it-for)
- [Gallery](#gallery)
- [Download](#download)
- [Features](#features)
- [Scripts and AI agents](#scripts-and-ai-agents)
- [FAQ](#faq)
- [Building from source and contributing](#building-from-source-and-contributing)
- [License](#license)

## From pattern to photo

<p align="center">
  <img src="assets/screenshots/app.webp" alt="Rustle3D with a project open: the pattern of a top, layered circle skirts and leggings with numbered seams, the outfit draped on an avatar in the 3D view, and the piece's inspector" width="900">
  <br><em>One project in the app: the pattern on the left, its seams numbered; the drape in the middle; the selected piece's settings on the right.</em>
</p>

1. **Pattern.** Start from a template (T-shirt, shirt, hoodie, jeans,
   leggings, dress, circle skirt…) or draw the pieces yourself. The same
   number on two edges means they are sewn together.
2. **On the body.** The cloth simulation sews and drapes the garment on
   the avatar, layer over layer. Sheer fabrics like tulle and organza let
   the layers underneath show through.
3. **Studio photo.** Light the scene, pick a lens, and render a
   path-traced photo, even while the avatar walks.

## Videos

Short videos filmed in the app, without a voice-over.

<table>
  <tr>
    <td align="center" valign="top"><a href="https://youtu.be/1J_dA7AA-EY"><img src="assets/screenshots/video-walk.webp" alt="Video: avatars walking in garments made with Rustle3D" height="160"></a><br><b>Garments on walking avatars</b></td>
    <td align="center" valign="top"><a href="https://youtu.be/Lezg00HkFMI"><img src="assets/screenshots/video-present.webp" alt="Video: a garment designed in Rustle3D, from pattern to photo" height="160"></a><br><b>A garment, from pattern to photo</b></td>
    <td align="center" valign="top"><a href="https://www.youtube.com/shorts/t5seE2by33g"><img src="assets/screenshots/video-short.webp" alt="Short video: sew it in 2D, watch it walk in 3D" height="160"></a><br><b>Sew it in 2D, watch it walk in 3D</b></td>
  </tr>
</table>

More on [the YouTube channel](https://www.youtube.com/@Jbm3D).

## Who is it for

- **Home sewists and cosplayers**: see how the garment hangs before you
  cut the fabric, made to your measurements or your child's, then print
  the pattern at 1:1 or on tiled A4 pages.
- **Fashion students and teachers**: learn pattern making and see right
  away how a change in 2D shows on the body.
- **Independent designers and small brands**: grade a design across
  sizes, check the fit, work out how much fabric to buy, and send a tech
  pack and markers to production, with fewer physical samples.
- **Pattern makers**: constraints, formulas on the measurements, grading,
  your Seamly2D and Valentina patterns, DXF-AAMA in and out, and the
  pattern projected onto the cutting table.
- **3D artists and game developers**: garments that are actually sewn
  and draped, exported to glTF, USD (moving too), OBJ, STL or (through
  your own Blender) FBX, with LODs, normal maps and skinning for game
  engines.
- **Developers and AI agents**: drive everything from scripts, the `r3d`
  command line or an MCP server.

## Gallery

Garments drafted, sewn and draped in the app.

<p align="center">
  <img src="assets/screenshots/prom.webp" alt="Studio photo rendered in Rustle3D of an avatar in a sleeveless pink top and full, layered sheer circle skirts" height="360">
  <img src="assets/screenshots/stripes.webp" alt="An avatar with long hair walking in a cropped striped top and a light A-line skirt, in Rustle3D's 3D view" height="360">
  <br><em>Layered circle skirts in tulle and organza (studio photo); a striped top and an A-line skirt (3D view)</em>
</p>

<p align="center">
  <img src="assets/screenshots/screen2.png" alt="An asymmetric dress: its two pattern pieces with smocking in 2D, and a path-traced studio photo of the dress draped on the avatar" width="900">
  <br><em>Pattern and studio photo of an asymmetric dress with smocking</em>
</p>

<p align="center">
  <img src="assets/screenshots/screen3.png" alt="A jogging suit: the pattern pieces of the sweatshirt and the joggers in 2D, and the outfit draped on the avatar in the live 3D view, in jersey" width="900">
  <br><em>A jogging suit in jersey, draped live in 3D</em>
</p>

## Download

Get the latest version from [app.rustle3d.com](https://app.rustle3d.com) or the
[releases page](https://github.com/jbm-home/rustle3d/releases/latest):

| System | Download |
|---|---|
| **macOS** 12 or later, Intel and Apple silicon | `Rustle3D-<version>-macos-universal.dmg`: open it and drag Rustle3D onto Applications |
| **Windows** 10 or 11, x64 (Windows on Arm runs it too) | `Rustle3D-<version>-windows-x64-setup.exe`: the installer, no administrator rights needed |
| **Linux** x64, with GTK 3 and Vulkan | `Rustle3D-<version>-linux-x86_64.AppImage`: make it executable and run it; or `Rustle3D-<version>-linux-x64.tar.gz`: unpack it and run `./rustle3d` |

The packages are not signed yet, so the first launch needs one extra
confirmation: the [user guide](docs/user-guide.md#installing) shows how,
system by system. The user guide is also the place to learn the app, from
the first template to the photo of the finished garment.

The 3D view needs a graphics card with Metal (macOS), Direct3D 12
(Windows) or Vulkan (Linux); any card from the last ten years should do.

## Features

| Area | What you can do |
|---|---|
| **Templates** | Drafted to the body's measurements: T-shirt, shirt, hoodie, trousers, jeans, joggers, leggings, shorts, dress, straight, A-line and circle skirts, tote bag, cushion; for children, a baby bodysuit, a pyjama, a jogging suit and a sweatshirt. A pattern library, with free patterns from the website in its Online tab. |
| **Patterns (2D)** | Line and Curve tools, darts, pleats, holes, notches, symmetric half pieces, cut and join. Constraints, dimensions and formulas on the measurements (`waist / 4 + 10 mm`). Numbered seams, versions of the project to go back to. |
| **Sewing** | Sew edges together, see direction and length mismatches, gather, add ease, match both sides in one click. Buttons and zippers close the garment. Construction details: elastic and shirring, topstitching, interfacing, quilting over a padding. |
| **Drape (3D)** | Real-time XPBD cloth simulation on the GPU, with collisions, self-collision, pins and pulling the cloth with the mouse. Several garments in layers; Untangle frees cloth caught through itself. Edit on the body: drag a hem or a seam in 3D and the pattern follows. |
| **Fabrics** | Cotton, denim, jersey, silk, wool, sheer tulle and organza, glossy stretch latex and creasing leather. Measure my fabric: a few tests at home on a sample, and the garment drapes like it. Prints along the grainline (stripes, gingham, dots, your own image) and each fabric's weave up close. |
| **Avatars** | A lifelike body set by its measurements: adults, and children from 3 months to 14 years; skin tones, faces, hairstyles and underwear, or a grey dress form. It walks, turns and raises its arms, or plays captured motions (BVH). Imported scans and characters (OBJ, glTF, PLY, STL). |
| **Sizes and fit** | Grading over a size range (women's, men's, children's, babies'), shown in EU, US or UK sizes or letters, each size draped on a matching body; fit maps and a virtual tape measure; centimetres or inches. |
| **Production** | Markers with yardage and cost, a tech pack PDF, a projector mode for cutting on the table. |
| **Photos** | Path-traced studio photos of the draped garment: studio lighting or a real place from an HDR image, a lens from 18 to 200 mm, up to 4K. |
| **Exchange** | Open formats only: patterns in SVG, PDF (1:1, tiled), DXF-AAMA; DXF, SVG and PDF import, Seamly2D and Valentina patterns and measurement files, GarmentCode patterns; the draped garment in glTF/GLB, OpenUSD (moving too), OBJ and STL (FBX converted by the Blender you have installed), and game-ready exports (LODs, normal maps, skinning). |
| **Automation** | A headless CLI (`r3d`) and an MCP server, headless or attached live to the open app. |

The app is in English, French, Spanish, Italian and Chinese.
[app.rustle3d.com](https://app.rustle3d.com/en/features/) lists every
feature in detail.

## Scripts and AI agents

Everything the app does is also a command, which scripts and AI agents
can run. Each package comes with `r3d`, the command-line tool:

```sh
r3d new Skirt.r3d                                  # a new project
echo '[{"type": "template.apply", "template": "a_line_skirt"}]' | r3d run Skirt.r3d -
r3d simulate Skirt.r3d                             # drape it, without the app
r3d render Skirt.r3d --view photo --out skirt.png  # a studio photo of it
r3d mcp --project Skirt.r3d                        # serve it to an AI agent over MCP
```

The app can also let an agent work on the project open on screen: its
**Agents** button walks you through it (off by default) and gives the
settings to copy into your agent. While the agent works, the app follows
the pieces it draws and shows its drapes as they are computed. Every
command and its parameters: [`docs/commands.md`](docs/commands.md).

<p align="center">
  <img src="assets/screenshots/demo.gif" alt="Rustle3D in use: an AI agent connected over MCP drafts jeans and a shirt that drape on the avatar, the shirt gets a blue gingham print; the avatar walks; then the photo scene lights the outfit with a neon-lit place and refines the photo in the 3D view" width="900">
  <br><em>An AI agent connected over MCP drafts an outfit in the open app</em>
</p>

## FAQ

**Is Rustle3D really free, also for commercial work?**
Yes. It is free to use for any purpose, and the patterns, garments and
images you make are yours. There is no paid version and nothing to
unlock. See [License](#license).

**Do I need to know pattern making?**
No. The templates draft themselves to the body's measurements, and the
app's Learn panel shows where things are. The first tutorial takes you
to a T-shirt on a body.

**Can I print my patterns?**
Yes: export them to PDF at 1:1 or on tiled pages, to SVG, or to
DXF-AAMA for cutting software and plotters. A projector mode also
shows the pattern on the cutting table.

**Can I use my existing patterns and measurements?**
Rustle3D imports DXF, SVG and PDF patterns, GarmentCode patterns, and
Seamly2D and Valentina patterns and measurement files.

**Can I make clothes for children?**
Yes: the avatar can be a child from 3 months to 14 years, with
children's templates and size ranges by age.

**Do I need a powerful computer?**
No: any graphics card from the last ten years should do (Metal on
macOS, Direct3D 12 on Windows, Vulkan on Linux).

**Can I dress my own character or a 3D body scan?**
Yes: import it as an avatar (OBJ, glTF, PLY or STL) and drape the
garment on it. It walks like the built-in body.

**Do I need AI to use it?**
No. AI agents can drive Rustle3D through its MCP server, for people who
want that; it is off by default and nothing in the app depends on it.

**Where do I learn to use it?**
The [user guide](docs/user-guide.md) walks from the first template to
the photo of the finished garment.

## Building from source and contributing

Rustle3D is written in Rust (the core: geometry, cloth simulation,
rendering) with a Flutter desktop interface.
[`docs/building.md`](docs/building.md) walks through installing the
tools on each system, building and running the app, and the project's
layout. Contributions are welcome: read
[`CONTRIBUTING.md`](CONTRIBUTING.md) first, including the clean-room
policy, and see [`ROADMAP.md`](ROADMAP.md) for what is coming. Questions
and ideas are welcome on [Discord](https://discord.gg/sKCjNEEtEv).

## License

GNU General Public License v3.0 or later (GPL-3.0-or-later), see
[`LICENSE`](LICENSE) and [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
Rustle3D is free to use for any purpose, including commercial work; the
garments, patterns and images you make with it are yours, under any terms
you choose. If you distribute a modified version of Rustle3D, it must stay
under the GPL with its source code available. Contributions are welcome
under the [Contributor License Agreement](CLA.md), see
[`CONTRIBUTING.md`](CONTRIBUTING.md).
