# How the snow works

[中文](snow.zh.md)

The top edge of a window is a roof, the bottom edge its eaves, and the Dock lies at the foot of the hill. Water goes round: from the sky to a roof, from there to the next roof or the Dock, off the screen, and back to the sky. One thermometer and one wind drive all of it, so every change on the desktop has a cause.

There is one scale: **a point is two centimetres and a minute is an hour.** Snow twenty points deep is forty centimetres. Settling, bonding and melting are converted with the same scale, so they don't each need a speed of their own. Day and night follow the real clock.

## What a ledge remembers

Each window and the Dock keep their snow in columns two points wide. A column has a depth, a density, a bond, a base and a crust; the ledge as a whole has a wetness.

- **Density** goes from fresh snow (0.1) to packed snow (0.45). Weight and pressure raise it, the depth shrinks, the mass stays the same.
- **Bond** goes from 0, just disturbed, to 1, long at rest. Strength is a power of the density times the bond. It decides how steep the wall of a groove can stand, and how large the lumps are.
- **Wetness** comes with a thaw: the snow turns a little darker and clearer. When it freezes again it gets a crust, and the crust breaks when you touch it.

A window that is dragged keeps its snow, and so does one that moves to another display. While the Mac sleeps, the weather goes on; when you come back, the snow that would have fallen has fallen.

## What happens, and where it comes from

| What you see | What it follows |
|---|---|
| Flakes of many sizes, more large ones in heavy snow | Size distribution of Gunn and Marshall (1958), fall speeds of Locatelli and Hobbs (1974) |
| Air that swirls behind a moving window and carries the flakes | Stable fluids, Stam (1999) |
| Snow that slides when a window is shaken | Depth-averaged avalanches, Savage and Hutter (1989) |
| Snow that gets thinner under its own weight | The compaction law of SNTHERM, Jordan (1991) |
| Old snow that holds better than new snow | Strength and density, Jamieson and Johnston (2001) |
| Drops, and icicles where it dripped | Hanging drops; icicle profile z^(3/4), Short, Baygents and Goldstein (2006) |
| Frost that grows in feathers | Branches at 60° that compete for vapour |

The formulas, their units and the range in which they hold are collected in two research notes, in Chinese: [falling snow](physics-sources.md) and [lying snow, melt water and ice](physics-sources-2.md).

## What is not true to life

| | What was changed | Why |
|---|---|---|
| Walls of a groove | Stand about a third as high as the numbers allow | Otherwise snow twenty points deep never falls over, and looks like foam |
| Bonding | Recovers exponentially, in two and a half minutes on the desktop | Measured recovery is a very slow power law. Both agree early on, later ours is too fast |
| Melting | Three to six times faster | A thaw lasts ten minutes or so; the snow has to be gone by then |
| Spacing of drops | 40 to 160 points | About one point in reality, which would be a curtain of water |
| Size of a drop | About ten times larger | Otherwise you couldn't see it |
| Icicles | Wider, and at most a finger's width long | They must not cover what is below |
| Frost | Dozens of times larger | Real frost grows a few millimetres in a night |
| Houses, trees and decorations | Not to scale at all | They are toys |

## How it stays quiet

Slides that happen by themselves keep a distance from each other, on all displays together. One slide may set off the next below, up to three in a row. The window you are typing in is left alone. The front layer is redrawn only while something in it moves, and there is no work at all once the snow is gone.

## The looks

Shape and movement are shared; a look only draws them. Three of them, "Fresh snow", "Hills in mist" and "After snow", follow the light in real snow. It scatters many times before it comes out, so there are no highlights: only a bright upper face, a shaded front, and a ragged border between the two. "Fresh snow" and "Hills in mist" find the brightest part of your wallpaper and take it for the sun. The other looks don't pretend to be snow. They are paint, paper, ice, glass, pixels or print, and still show the same snow getting deeper, wet, frozen or broken.

The code is in `Sources/Deskmas`: `Bank` is the lying snow, `Slides` how it leaves, `Flakes` and `Air` the falling snow and the wind, `Climate` the weather, `Eaves` and `Frost` water and ice, `Scene` puts it together. The looks are in `Resources/Shaders.metal` and `Resources/looks`.
