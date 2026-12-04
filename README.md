# RL: Swing Spinner

Swing timers as small spinning circles, one for each weapon. They look like the swing timer on
WoW Forever's gamepad reticle, and work with a mouse and keyboard or the gamepad UI.

**WoW Forever only.** It's the only version of the game with swing timer events.

## Getting started

1. Install it and log in. The main hand spinner is on by default, and shows while your next
   swing fills.
2. Open Edit Mode to drag each spinner where you want it, or pick the Cursor or Nameplate style
   in the settings to have them follow your pointer or your target.
3. Change the rest in the settings: `/ss` or `/swingspinner`, the minimap's addon
   drawer, or Esc → Options → AddOns → Swing Spinner.

## Features

### A spinner for each weapon

The main hand, off hand and ranged weapon each get their own spinner. A spinner fills as its next
swing comes round, with the same animation as the gamepad UI. The off hand and ranged spinners
only show while you have a weapon equipped there. The main hand shows unarmed too.

### Shown when you need them

Each spinner always shows while its swing recharges, like the gamepad UI's timer. Under
`Between Swings`, pick when it stays up once its weapon is ready: `Never`, `In Combat` or
`Always`. Then pick how it looks while it waits: full, empty or faded.

`In Combat` turns on as soon as you start attacking, or as soon as an enemy attacks you. It
doesn't wait for the first hit to land.

### Your look

Each spinner keeps the game's own colors, or takes a color you pick, white included. Each has its
own size and opacity. Once a weapon is ready, its spinner can stay full, empty or faded, or hide.
Spinners can also start full and drain, and show the seconds left in the middle.

### One circle for both hands

With `Combine With Main Hand` on the off hand tab, both hands share one circle, like the gamepad
UI. The off hand is the left half and the main hand the right. Without an off hand weapon, the
main hand fills the whole circle.

The ranged tab has its own `Combine With Main Hand`. Melee and ranged attacks never swing at the
same time, so the ranged spinner takes the whole circle over instead of half. The circle shows
the weapon you attacked with last, in that weapon's color.

### Three styles: fixed, cursor or nameplate

Pick a `Style` at the top of the General tab. A preview shows the spinners in that spot, and
only the chosen style's settings show under it.

- **Fixed:** every spinner sits where you place it in the game's Edit Mode. Click one there to
  change its size and opacity in place. `Reset Positions` puts them all back.
- **Cursor:** the spinners follow your mouse pointer, at an offset you set. In the gamepad UI,
  where the pointer is hidden, they use their fixed location.
- **Nameplate:** the spinners sit beside your target's nameplate, on the side and at the gap you
  set. Friendly targets only count with `Include Friendly Targets`. Without a nameplate to sit
  beside, they hide.

With Cursor and Nameplate, the spinners line up side by side in the order they appear. The first
one sits nearest the pointer or nameplate, and the others close up as spinners before them hide.
Nameplate addons work too. The spinners then sit beside the whole nameplate, which may not line
up exactly with the addon's bar.

### The gamepad UI

The spinners work in WoW Forever's gamepad UI too. While any spinner is turned on, the reticle's
own swing timer is hidden, so you don't get two. Turn every spinner off and it comes back.

The game's swing timer bars are left alone, so you can use them alongside the spinners.

## Reference

<details>
<summary><b>Settings</b></summary>

Everything is in `/ss` (also under Options → AddOns). The tables follow the tabs from top to
bottom.

**General: Style**

| Setting | Option | Default | What it does |
|---|---|---|---|
| `Style` | `Fixed` | Default | Spinners sit where you placed them in Edit Mode. |
|  | `Cursor` |  | Spinners follow the mouse pointer. With a controller, they use their fixed location. |
|  | `Nameplate` |  | Spinners sit beside your target's nameplate. |
| `Horizontal Offset` | -100 to 100 | 24 | Cursor only. From the pointer's tip to the first spinner. |
| `Vertical Offset` | -100 to 100 | -8 | Cursor only. From the pointer's tip to the spinners. |
| `Side` | `Right` or `Left` | `Right` | Nameplate only. Which side of the nameplate the spinners sit on. |
| `Gap` | 0 to 40 | 4 | Nameplate only. Points between the nameplate and the spinners. |
| `Include Friendly Targets` | On or off | Off | Nameplate only. Spinners also sit beside friendly targets' nameplates. |
| `Fixed Location` |  |  | Fixed only. Open Edit Mode to drag each spinner. Click one to change its size and opacity. |
| `Reset Positions` | Button |  | Fixed only. Moves every spinner back to its default place. |

**General: Behavior**

The Style preview's spinner swings with these settings, so a change shows there at once.

| Setting | Option | Default | What it does |
|---|---|---|---|
| `Spinner Behavior` | `Fill` | Default | A spinner fills as its swing comes round. |
|  | `Drain` |  | A spinner starts full and empties. |
| `Show Countdown` | On or off | Off | The seconds left, in the middle of each spinner. |

**General: Between Swings**

Each spinner shows while its swing recharges. These say what it does once its weapon is ready,
until the next swing. Only for weapons you have equipped.

| Setting | Option | Default | What it does |
|---|---|---|---|
| `Show` | `Never` | Default | A spinner hides as soon as its weapon is ready. |
|  | `In Combat` |  | It stays up while you're in combat, whether you start the fight or an enemy attacks you. |
|  | `Always` |  | It stays up all the time. |
| `Look` | `Full` | Default | A full circle. Shown unless `Show` is `Never`. |
|  | `Empty` |  | Only its background ring. |
|  | `Fade` |  | A full circle at `Fade Opacity`. |
| `Fade Opacity` | Percent | 35% | How faded it is. Shown with `Look` set to `Fade`. |

**Main Hand, Off Hand and Ranged**

Each tab has the same settings for its spinner.

| Setting | Option | Default | What it does |
|---|---|---|---|
| `Enable` | On or off | On | Whether this spinner is used. |
| `Combine With Main Hand` | On or off | Off | Off hand and ranged only. The off hand shares the main hand's circle as its left half. The ranged spinner shares the whole circle, which shows the weapon you attacked with last. Both use the main hand's place, size and opacity. |
| `Default Color` | On or off | On for the main hand | Uses the game's own colors. |
| `Color` | Color | Gold, orange, green | The spinner's color. Shown with `Default Color` off. |
| `Size` | Percent | 100% | From 50% to 300%. |
| `Opacity` | Percent | 100% | From 10% to 100%. |

</details>

## Development

The settings libraries (`libs\AX_Modules`, `libs\AX_Settings`) live in their own repo,
[AX_Libs](https://github.com/RL-addon-dev/AX_Libs). The CurseForge packager pulls them in for each
release, at the tag in `.pkgmeta`. To work on the addon, clone them into `libs`:

```
git clone https://github.com/RL-addon-dev/AX_Libs.git libs
```

## Credits and license

RL: Swing Spinner is free software under the **GNU General Public License v3** (see
`LICENSE` and `NOTICE`).

- The settings window and its UI toolkit (`libs\AX_Settings`, `libs\AX_Modules`) are based on
  **WaypointUI** by **AdaptiveX** (GPLv3).
- The spinner's art and animation are the game's own, from the gamepad UI's swing timer.
