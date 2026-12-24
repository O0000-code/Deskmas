<p align="center"><img src="docs/media/icon.png" width="112" alt=""></p>
<h1 align="center">Deskmas</h1>
<p align="center">Snow that piles up on your windows and the Dock.</p>
<p align="center">
  <a href="https://github.com/O0000-code/Deskmas/releases/latest"><img alt="Download for macOS" src="https://img.shields.io/badge/Download-macOS-20513E?style=flat-square&amp;labelColor=30363D"></a>
  &nbsp;
  <a href="https://github.com/O0000-code/Deskmas/releases/latest/download/Deskmas-film.mp4"><img alt="Demo with sound (22 seconds)" src="https://img.shields.io/badge/Demo_with_sound-22s-20513E?style=flat-square&amp;labelColor=30363D"></a>
</p>

![A window is shaken, its snow comes down on the next window and then on the Dock](docs/media/hero.webp)

Shake a window and the one below catches the snow. Shake that one and the snow lands on the Dock. Leave it alone and the snow builds up until it slides off or the weather warms up and it melts.

There are also decorations in ten styles, 70 wallpapers and 18 sets of folder icons. It is free, native (Swift and Metal), never connects to the internet and collects nothing. It needs macOS 14 or later and a Mac with Apple silicon.

<sub>The films on this page show a staged desktop. The snow in them is drawn by the app's own code.</sub>

## Snow

![The pointer pushes snow along the top of a window](docs/media/push.webp)

- **You can push it.** The pointer heaps snow up in front of it and leaves a groove that new snow fills in. Press from above and you get a dent. Sweep fast and powder flies.
- **Windows catch falling snow.** Stack a few and shake them one at a time to pass the snow down to the Dock.
- **The weather changes.** Under "Natural", one round takes about a hundred minutes: snow, thaw, ice, frost, and snow again. Or choose light, medium or heavy snow that never stops and never melts. Depth, wind, and dry or sticky snow are yours to set.
- **It stays out of the way.** Snow falls behind your windows and never takes a click. The window you are typing in keeps its snow. With "Reduce Motion" on, nothing falls or blows; the snow only gets deeper and thinner.

![The Dock with a small town on it. The icons grow under the pointer and lift their snow](docs/media/town.webp)

Turn on **Winter village** in the snowflake menu to put cottages on your windows and a little town on the Dock. For the town to appear, enable **Dock** under **Placement** and allow Accessibility access. If you use Dock magnification, the icons lift the snow as they grow.

### Ten looks

![The same snow in ten looks](docs/media/looks.webp)

The movement is the same in all of them, only the drawing changes. You can switch at any time and keep the snow that lies there. From left to right, top to bottom: Fresh snow, Hills in mist, After snow, Oil paint, Layered paper, Ice crystal, Frosted glass, Pixels, Layers, Grain. "Fresh snow" takes its light from your wallpaper.

### Ice

![Frost along the top of a window, icicles along the bottom](docs/media/ice.webp)

In a thaw, water drips from the bottom edge of a window. When the cold comes back, icicles grow where it dripped, and in clear cold weather frost grows along the top.

The movement follows published measurements and models: the size and speed of snowflakes, how a layer of snow slides, how it packs under its own weight, how air flows around a moving window. A few things are not true to life, so that you can see them. [How the snow works](docs/snow.md) says which, and by how much.

## Decorations

![Ten styles, two things from each](docs/media/decorations.jpg)

Each style comes from a craft or a tradition, with its own objects and its own way of moving. You use one at a time: something hangs below the menu bar, something stands on a window, and one icon in the Dock wears a hat. From left to right, top to bottom:

| Style | Where it comes from | What it starts with |
|---|---|---|
| Botanical plates | Books of plants and birds from the 19th century | Mistletoe, robin, holly |
| Torn paper | Torn coloured paper that moves like stop motion | Stocking, cat, paper crown |
| One bit | The black and white dots of the first Macintosh | Wrapped mouse, mouse with a tree, cap |
| Straw | Finnish himmeli and the Swedish Christmas goat | Himmeli, straw goat, straw star |
| Wool | The eight-petalled rose of Selbu in Norway | Mittens, scarf, bobble hat |
| Papercut | Silhouettes, lit from behind after dark | Turning lantern, lamplighter, rooftops |
| Printed card | 1950s cards printed in a handful of inks | Mobile, deer, party hat |
| Woodwork | The turned wood of the Ore Mountains in Germany | Fan-tailed bird, Christmas pyramid, nutcracker's hat |
| Ink and wash | Home as the Swedish painter Carl Larsson drew it | Apple and gingerbread garland, sleeping dog, Lucia crown |
| Old master | Avercamp's people on the ice, about 1625 | Skates, skaters, black felt hat |

What hangs sways in the wind, and you can pull it. What stands on a window wobbles when you shake the window, and many things do something when you click them. Candles and lamps burn from 16:30 to 7:30. When something hangs into a window, it turns clear under the pointer and the click goes to the window.

## Wallpapers

![Twenty of the seventy wallpapers](docs/media/wallpapers.webp)

16 photographs, nine paintings from Avercamp to Monet, five pictures drawn entirely by code, and 40 made with an image model: illustration, handmade materials, and quiet ones for a calm desktop. All are at least 3456 × 2240. The app remembers the wallpaper you had, so you can go back.

## Folder icons

![One folder from each of the 18 sets](docs/media/folders.webp)

Every set has twelve icons, for Desktop, Documents, Downloads, Music and so on; "Advent Numbers" has 1 to 24. Drop a folder on an icon to change it. "Restore all" puts everything back. Folders that already have an icon from somewhere else are left alone.

It also works from the command line:

```sh
APP=/Applications/Deskmas.app/Contents/MacOS/Deskmas
"$APP" --dress ~/Projects/letters --set stitch --role documents
"$APP" --undress                 # every folder back to normal
```

<details><summary>Names of the sets and roles</summary>

Sets: pendant, native, line, sheets, costume, animals, crayon, potato, stitch, knit, ginger, delft, redcut, stamp, water, marble, bit, advent.
Roles: desktop, documents, downloads, pictures, music, movies, apps, projects, work, home, travel, archive. For advent: 01 to 24.

</details>

## Sound

Off until you switch it on. You can have the quiet outdoors or a fireplace, a music box or a piano, and the snow itself: a slide, a push, a drip, a breaking icicle, each from its own side of the screen. It fades out while another app plays something, and it is silent during calls.

## Install

1. Download `Deskmas.zip` from [Releases](https://github.com/O0000-code/Deskmas/releases/latest), unzip it and move Deskmas to Applications.
2. Open it. The app is not notarised by Apple, so macOS stops it the first time. Go to System Settings → Privacy & Security and choose "Open Anyway".
3. It lives in the menu bar.

**Permissions.** Snow on windows needs none: the app reads where windows are, never their titles or contents. Snow and hats on the Dock, and clicking or dragging decorations, need Accessibility. With it the app reads where the Dock is and where the icons in the Dock and on the desktop are, and nothing else. Changing a folder's icon touches none of the files inside.

**What it costs.** Snow runs at 60 frames a second. On an otherwise idle M4 Pro with one Retina display, that takes 15 to 20 % of one CPU core, and decorations can add up to 60 % to that. Memory is about 0.4 GB on the built-in display of a 16-inch MacBook Pro and 0.7 GB at 2560 × 1440, nearly all of it full-screen layers for the graphics chip. While a full-screen app covers the display it does next to nothing. In Low Power Mode it runs at 30 frames, and you can have it stop snowing on battery.

**To remove it,** choose Restore on the General page to get your wallpaper and folder icons back, quit from the menu bar and throw the app away.

## Build it yourself

You need Xcode 16 or later. Clone the repository, download `media.zip` (the wallpapers and icons) from Releases and unzip it into `build/`. Then:

```sh
sh scripts/build.sh              # makes dist/Deskmas.app
sh tests/run.sh                  # snow: 189 checks, no screen needed
sh tests/decor.sh check          # decorations
sh tests/walls.sh                # wallpapers
bash tests/folders.sh              # folder icons, on throw-away folders only
```

## Licence and credits

The code is under [GPL-3.0](LICENSE). The pictures and sounds made for Deskmas are under [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/). Pictures by others keep their own licences. [NOTICE.md](NOTICE.md) lists all of them.

- **Photographs** by Vincent Guth, Bonnie Moreland, Tricia Gray, Mary, Stefan Stefancik, Dana Tentis, Matt Bango, Kelly Ishmael and Bob Richards (CC0, from StockSnap), and Dietmar Rabich ([CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), cropped).
- **Paintings** by Hendrick Avercamp, Lyman W. Atwater, Caspar David Friedrich, Viggo Johansen, Carl Larsson, Claude Monet, Bruno Moras and Hermann Dischler, all in the public domain. The two Dischler paintings were photographed by Axel Killian ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), cropped).
- **Plants and birds** in "Botanical plates" by Otto Wilhelm Thomé and J. G. Keulemans, in the public domain.
- **Stars** in "The Real Sky on Christmas Eve" from [d3-celestial](https://github.com/ofrohn/d3-celestial) by Olaf Frohn (BSD).
- **Made with OpenAI models:** 40 wallpapers, the artwork of the folder icons, most of the decorations, and the sounds. We chose from the results, then cut out, fitted and mixed them.
