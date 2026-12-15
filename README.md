# RaidSarcasm

Choose a raid joke, see the complete sentence and send it as a local `EMOTE` in the original World of Warcraft Mists of Pandaria 5.4.8 client (Interface 50400).

**1.0.0** · [Download RaidSarcasm.zip](https://github.com/Interacti0n/Raid-Sarcasm/releases/download/v1.0.0/RaidSarcasm.zip) · [All releases](https://github.com/Interacti0n/Raid-Sarcasm/releases) · [Changelog](CHANGELOG.md)

## Getting started

1. Close the game. Back up your existing RaidSarcasm saved variables if you plan to roll back to 0.4.0. Extract the `RaidSarcasm` directory from `RaidSarcasm.zip` into `World of Warcraft/Interface/AddOns`. Check that `RaidSarcasm.toc` and `Bindings.xml` are directly inside the addon directory. Enable the addon at character selection.
2. Open the menu with `/rsmenu show`. Click the header to expand it or the star for Favorites. Picking a category opens a separate window. Existing category macros open this window.
3. Select a target, browse with the wheel or page buttons and click a line. The preview includes your character's name. Changing targets or language clears the selection.
4. Click **Test** to print the full sentence to your own chat. It works during cooldown and leaves history and usage counts untouched.
5. Only **Send** posts the line. The picker closes on success. A shared three-second cooldown applies by default. Local emotes are visible to nearby players and can be missed by distant raid members.

## Finding a line

- Switch between the most recently opened category, **Favorites**, **Recent** and **Search**. Search matches words without Slovak or Czech accents, category names and slash commands. Press Enter or Escape to leave the search field.
- Click a star to add or remove a favorite. Under **Favorites**, select a line and use the up or down arrows to move it, even across pages. Your order is saved with the profile.
- Click **Hide** to put a line away. Open **Hidden** in the expanded menu or type `/rsmenu hidden` to preview and restore it. The hidden list follows your language, mode and active packs. Hiding keeps its star and usage history.
- **Recent** keeps the last ten distinct lines. **Most used** ranks lines by sends in this profile. Counts describe requests sent to WoW. They cannot establish delivery. Only line IDs and counts are kept in usage data.
- **Guild** starts with 260 built-in lines plus your custom lines for the current language. **PUG** shows 107 gentler built-in lines. With both raid packs enabled these totals rise to 287 and 124 per language. The filter also applies to Favorites, Search, Recent and Most used. Switch manually in the picker, menu or settings. Both modes use the same local emote channel.
- Click the language button in the picker to cycle through automatic, English, Slovak and Czech. An asterisk indicates that emotes follow the menu language. Use Escape to close the picker when no text field has focus.

## My categories and custom lines

Under **Settings → My categories**, create or rename a category. Choose a unique name of up to 22 characters and 48 UTF-8 bytes. Open the category from the expanded menu in Guild mode. Use the menu page buttons when more than 28 categories are visible. Renaming preserves your lines, stars and ordering. Only empty categories can be deleted. Check hidden lines and all three languages first. Click **Delete** twice within four seconds to confirm.

In Guild mode, open a category and choose **New**. Write the part after your character's name, for example `hands %t a map.` Include exactly one `%t` for the target. Avoid line breaks, control characters and vertical bars. Both template and final text must fit in 255 UTF-8 bytes. The counter includes the target when present. A longer target may require shortening a saved line before sending.

- New lines default to the active emote language. Click the language in the editor to change it or select **All languages**. Text stays as written.
- Enter saves. Closing, switching categories or pressing Escape preserves the draft until logout or reload. **Cancel** discards it.
- Select your line to edit it or click **Delete** twice within four seconds. Editing retains the favorite and usage history. Deleting clears both.
- A custom line matching a built-in translation appears once in that language. Each original keeps its own ID for favorites, history and usage when the texts differ again.

## Sharing lines

1. Under **Settings → Transfer**, select all custom lines or a single category with the arrows. Clicking a name in **Settings → Categories** opens its export directly. A single category includes its built-in translations and custom lines in every language. The **All custom lines** option also includes the names of empty personal categories.
2. Click **Export** and press Ctrl+C. Each RS2 part holds at most 30,000 bytes. Use the part arrows to copy each part separately and keep them in order. Review the plain text before sharing.
3. On the other profile, paste one part at a time into the import field and click **Import**. Older RS1 strings are supported. Each part is validated before any changes. Repeating a part skips existing lines. A personal category with the same name is reused. The old 100-line limit is gone.
4. Stars, hidden settings, usage, profile preferences and pack activation stay with each profile. If importing lines for an optional raid, enable its pack to see them.

## Settings and shortcuts

Open **Interface → AddOns → RaidSarcasm** outside combat. Changes apply immediately. General settings include compact view, window locking, 75–125% scale, cooldown and an optional minimap button. Drag either header to save its position. Reset clears both positions and restores 100% scale. Under Categories, pin, reorder within each group, or hide categories. Hiding a category only removes the menu button.

Under **Appearance**, select Midnight, Forest or Ember and adjust window opacity from 50% to 100%. Settings stay fully opaque. Enable **Siege of Orgrimmar** and **Throne of Thunder** individually here. Both start off. Disabling a pack keeps its lines, stars and usage for when you enable it again.

Personal settings are the default. The first activation of **Shared account profile** copies the current personal profile. Other characters can opt into that same profile. Turning sharing off restores the original personal profile. The profile includes layout, languages, history, favorites and custom lines. Existing 0.4.0 custom lines migrate to **All languages**. Favorites migrate from slot numbers to stable IDs. The older client addon cannot read the new custom line format.

Open **Key Bindings → RaidSarcasm** to assign menu, favorites and recent shortcuts. No keys are assigned automatically. The optional minimap button and ElvUI DataText toggle the menu on left click and open favorites on right click. Enable the DataText in an ElvUI panel of your choice. Drag the minimap button to move it. ElvUI is optional.

The menu follows the client locale by default, with English for unsupported locales. Old unsupported overrides return to automatic selection. Emotes follow the menu unless overridden. Codes are case insensitive. English (`enUS`, also `enGB`), Slovak (`skSK`) and Czech (`csCZ`, also `czCZ`) are included. Slash commands are identical in all languages.

| Command | Action |
| --- | --- |
| `/rsmenu` | Toggle the menu |
| `/rsmenu show` or `/rsmenu hide` | Show the menu or close both windows |
| `/rsmenu reset` | Clear both saved positions, center, collapse and show the menu at 100% scale |
| `/rsmenu settings` | Open settings outside combat |
| `/rsmenu language skSK` or `/rsmenu lang skSK` | Use a Slovak menu |
| `/rsmenu language auto` | Follow the client |
| `/rsmenu emotes enUS` | Use English emotes independently of the menu |
| `/rsmenu emotes auto` | Follow the menu language |
| `/rsmenu cooldown 5` | Set a shared cooldown from 0 to 60 whole seconds. Zero disables it |
| `/rsmenu favorites` | Browse favorites |
| `/rsmenu hidden` | Preview or restore hidden lines |
| `/rsmenu recent` | Browse the most recently used lines |
| `/rsmenu top` | Show the most frequently used lines |
| `/rsmenu search fire` | Search across categories |
| `/rsmenu categories` | List category commands by group |
| `/rsmenu help` | Show short help |

## Categories

The 26 standard categories each have ten lines per language. The two optional packs add one line per encounter. The commands work in all three languages.

| Group | Command | Opens |
| --- | --- | --- |
| Roles | `/losttank` | Lost Tank |
| Roles | `/badplay` | Low DPS |
| Roles | `/nothreat` | No Aggro |
| Roles | `/rsheal` | Healing |
| Roles | `/rsleader` | Raid Leader |
| Roles | `/rsrez` | Battle resurrection |
| Mechanics | `/rsfire` | Standing in Fire |
| Mechanics | `/rsinterrupt` | Missed Interrupt |
| Mechanics | `/rsmechanic` | Missed Mechanic |
| Mechanics | `/rstarget` | Wrong Target |
| Mechanics | `/rsbuff` | Missing Buffs |
| Mechanics | `/rsfood` | Food & flask |
| Raid | `/rspull` | Early Pull |
| Raid | `/rsdead` | Floor Inspector |
| Raid | `/rstourist` | Raid Tourist |
| Raid | `/rsoops` | Extra Pack |
| Raid | `/rsready` | Ready check |
| Raid | `/rssummon` | Summon |
| Raid | `/rsninja` | Ninja pull |
| Raid | `/rswipe` | Wipe |
| Other | `/rsafk` | AFK |
| Other | `/rsloot` | Loot Goblin |
| Other | `/rsexcuse` | Excuses |
| Other | `/rsgear` | Gear Check |
| Other | `/rsdc` | Disconnect |
| Other | `/rsrepair` | Repairs |
| Optional pack | `/rssoo` | Siege of Orgrimmar (14 lines) |
| Optional pack | `/rstot` | Throne of Thunder (13 lines) |

## Development and verification

- Add a unique category ID, slash command, group, icon, display order and gentle subset in `Emotes.lua`. Keep the old 0.4.0 slot maps unchanged. Use permanent message IDs in all three `Locales/` files. English fills missing messages. Adjust the expected counts and docs when extending the catalog.
- Run `lua tests/addon.lua` with Lua 5.1 in the project root. Mock tests exercise the TOC, migrations, UI actions, all 861 localized templates, cooldown, profile switching, hidden lines, favorite order, category management, multipart transfer, layout bounds and optional integrations.
- Run `python tests/package.py` with Python 3 to build and verify `build/RaidSarcasm.zip`. Only the TOC, its Lua files and the automatically loaded key bindings are packaged.

### In-game verification checklist

1. Fully restart the original 5.4.8 client after installation. Check the three language combinations, key bindings, old favorites, long custom text, UTF-8 paste and a profile switch across a reload and character change.
2. Test the screen corners, both scale limits, compact mode, minimap drag and Escape with and without ElvUI. Check fonts, textures, themes, opacity and optional DataText.
3. Enable both packs. Try a custom category, move favorites between pages and hide and restore one line. Verify the changes after a reload and try a category export and import.
4. With a willing nearby player, try **Test** and confirm the other player sees nothing. Change targets, verify the old choice clears, send once and check receipt and cooldown. Check PUG filtering.
5. Compare group and raid combat with the addon disabled and enabled. Check Blizzard compact frames during roster changes and inspect new Swatter or taint log entries. Simulated tests cannot establish the absence of combat taint.

## License

[MIT](LICENSE)
