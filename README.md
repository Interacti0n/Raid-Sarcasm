# RaidSarcasm

Choose a raid joke, preview it with your target's name and send it as a local `EMOTE` in the original World of Warcraft Mists of Pandaria 5.4.8 client (Interface 50400).

Current version **0.4.0**. [Download RaidSarcasm.zip](https://github.com/Interacti0n/RaidSarcasm/releases/latest/download/RaidSarcasm.zip) or see [CHANGELOG.md](CHANGELOG.md).

## Installation and use

1. With the game closed, extract the `RaidSarcasm` folder into `World of Warcraft/Interface/AddOns`. Check that `RaidSarcasm.toc` is directly inside it. Enable RaidSarcasm at character selection.
2. Click the title to expand the menu and choose a category. Each category command opens the same picker. Existing macros that previously sent random jokes now open the picker.
3. Browse with the wheel or arrow buttons. Choose a target and click a line to preview it. Changing targets clears the selection.
4. Click **Send emote**. Only this action sends chat. The picker closes on success. You can deliberately repeat a line after the cooldown. Messages are local emotes, so distant raid members may not see them.

Use **+** beside a line to save it to Favorites and **\*** to remove it. Favorites follow the selected emote language. Choose **Add your own** inside a category to write a line, for example `hands %t a map.` Your character's name precedes the emote. Include exactly one `%t` for the target. Avoid line breaks, control characters and vertical bars. Both the template and the final text must fit in 255 bytes. Enter saves the line, Escape cancels. Select a custom line and confirm **Delete** twice to remove it. Custom text stays as written when languages change.

## Settings

Open **Interface → AddOns → RaidSarcasm** outside combat. Changes apply immediately per character. Drag the menu title to reposition the menu. The picker can be moved while open and reopens beside the menu. Lock both windows, set the scale (75–125%), hide category buttons or change the cooldown (default 3 seconds). Hiding a category leaves its command and favorites available.

The menu follows the client locale by default, with English for unsupported locales. Old unsupported overrides return to automatic selection. Emotes follow the menu unless overridden. Codes are case insensitive. English (`enUS`, also `enGB`), Slovak (`skSK`) and Czech (`csCZ`, also `czCZ`) are included. Slash commands are identical in all languages.

| Command | Action |
| --- | --- |
| `/rsmenu` | Toggle the menu |
| `/rsmenu show` or `/rsmenu hide` | Show the menu or close both windows |
| `/rsmenu reset` | Center, collapse and show the menu at 100% scale |
| `/rsmenu settings` | Open settings outside combat |
| `/rsmenu language skSK` or `/rsmenu lang skSK` | Use a Slovak menu |
| `/rsmenu language auto` | Follow the client |
| `/rsmenu emotes enUS` | Use English emotes independently of the menu |
| `/rsmenu emotes auto` | Follow the menu language |
| `/rsmenu cooldown 5` | Set a shared cooldown from 0 to 60 seconds. Zero disables it |
| `/rsmenu favorites` | Browse favorites |
| `/rsmenu help` | List commands |

## Categories

The first ten categories have ten lines each. The other eight have five each, giving 140 built-in choices per language.

| Command | Opens |
| --- | --- |
| `/losttank` | Lost Tank |
| `/badplay` | Low DPS |
| `/nothreat` | No Aggro |
| `/rsfire` | Standing in Fire |
| `/rsinterrupt` | Missed Interrupt |
| `/rspull` | Early Pull |
| `/rsdead` | Floor Inspector |
| `/rstourist` | Raid Tourist |
| `/rsmechanic` | Missed Mechanic |
| `/rsafk` | AFK |
| `/rsheal` | Healing |
| `/rsloot` | Loot Goblin |
| `/rstarget` | Wrong Target |
| `/rsbuff` | Missing Buffs |
| `/rsoops` | Extra Pack |
| `/rsexcuse` | Excuses |
| `/rsgear` | Gear Check |
| `/rsleader` | Raid Leader |

## Development

The Lua files share WoW's private addon namespace. Register a category in `Emotes.lua` with a unique, permanent ID and command.

```lua
{ id = "example", command = "/rsexample" },
```

Add the matching entry to the `categories` table in each file under `Locales/`.

```lua
example = { label = "Example", messages = {
    "offers %t a complimentary practice run.",
    "checks whether %t has discovered the mechanic yet.",
}},
```

Keep the translations in matching order. Favorites use the category ID and slot number, so append lines and avoid reordering. The English text fills missing translation slots. Category buttons are generated automatically. Check the available space in the menu and settings panel when adding categories.

## Verification

Run `lua tests/addon.lua` from the addon folder with Lua 5.1. The simulated WoW API exercises the TOC, category commands, previews, explicit sends, cooldown, saved settings, target changes, favorites, custom lines, missing translations and optional ElvUI styling.

Before releasing, restart the 5.4.8 client and check the following in game.

1. Test the menu at screen edges and both scale limits with and without ElvUI. Check language changes and persistence across `/reload`.
2. Preview an emote, switch targets, and verify that the old selection clears. Confirm delivery and cooldown with a willing nearby player.
3. Compare group and raid combat sessions with the addon disabled and enabled. Use the settings before combat, then check Blizzard compact frames during roster changes and review new Swatter or taint log entries. The language controls no longer use Blizzard dropdowns. Mock tests cannot establish whether protected frame errors are resolved.

## License

[MIT](LICENSE)
