# Changelog

All notable changes to RaidSarcasm are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 1.0.0 - 2026-12-15

First stable release for the original Mists of Pandaria 5.4.8 client (Interface 50400).

**Upgrading from 0.4.0** — Favorites and custom lines migrate on login. Back up your saved variables before upgrading if you plan to switch back. Version 0.4.0 cannot read the new custom line format.

### Added

- Eight new standard categories and 120 additional lines per language for a total of 26 standard categories and 260 lines each in English, Slovak and Czech.
- Search, a ten-line recent list, usage counts, manual Guild and PUG filters, pinning and category ordering.
- Compact mode, keyboard bindings, optional minimap button and an optional ElvUI DataText.
- Opt-in shared account profile, per-language custom lines, editing, temporary drafts and validated plain text import and export.
- Create and rename personal categories, safely delete empty ones and browse additional menu pages.
- Hide and restore individual lines, reorder favorites across pages and test a line in your own chat without sending it or starting a cooldown.
- Three color themes and 50–100% window opacity per profile.
- Optional Siege of Orgrimmar and Throne of Thunder packs with 27 additional lines in each of English, Slovak and Czech. Use `/rssoo` and `/rstot` after enabling them in Appearance.
- Export a single category or the full custom collection, including empty personal categories. Import RS2 parts independently and keep compatibility with RS1.

### Changed

- Redesigned the grouped menu and separate five-row picker with a full preview, stars, quick language switching and dynamic heights.
- Persist both window positions, adapt to screen edges and keep target changes independent of list rebuilding.
- Use permanent IDs for built-in and custom favorites. Migrate 0.4.0 preferences and custom lines on login.
- Use whole seconds for cooldown settings. Keep all existing category commands and shorten help.

### Fixed

- Profiles with more than 100 custom lines can be edited and transferred. Split long exports at record boundaries and validate each part before import.
- Resolve favorites, history and usage when a custom line matches a translation. Keep the original IDs through language changes.
- Trim whitespace in migrated lines, reject incomplete UTF-8 data and preserve the selected export source when other categories are removed.
- Reject an overlong final message before sending, detect changed names as well as target GUIDs, and expire delete confirmation after four seconds.
- Preserve sparse saved lines, prevent duplicate custom entries across overlapping languages and retain drafts across category changes.

## 0.4.0 - 2026-12-14

### Changed

- Every category button and slash command opens a paginated picker. Only the explicit send button posts a local emote.
- Revised English, Slovak and Czech jokes. Removed the other ten translations and the generator that overwrote manual edits. Unsupported saved languages revert to automatic selection.
- Replaced the shared Blizzard language dropdown with buttons to address suspected combat taint. Live group and raid verification is pending.

### Added

- Preview with the target name, a target identity check before sending and a visible cooldown.
- Eight new categories, bringing the total to 18 categories and 140 lines per language.
- Per-character favorites, custom lines, category visibility, window locking, scale and separate menu and emote languages.

### Fixed

- Missing translations and incomplete category tables no longer break help or message browsing.
- Language codes accept mixed case, and the remaining cooldown rounds up to tenths.
- An unavailable options panel no longer prevents command registration.

## 0.3.0 - 2026-09-20

### Added

- Automatic localization for all eleven WoW addon locales.
- Manually selectable Slovak and Czech translations.
- A saved per-character language override with English per-string fallback.
- A language selector under Interface Options → AddOns → RaidSarcasm.
- `/rsmenu language`, `/rsmenu lang`, and `/rsmenu settings` commands.

### Changed

- Widened the menu to accommodate longer translated category names.
- Kept every slash command identical across languages.

## 0.2.0 - 2026-09-10

### Added

- Ten categories with ten emotes each, for a total of 100 messages.
- Categories for standing in fire, missed interrupts, early pulls, floor inspection, raid tourists, missed mechanics, and AFK moments.
- Automatically generated menu buttons and slash commands from a shared category registry.
- Per-character saved menu position, visibility, expanded state, and cooldown duration.
- Configurable shared cooldown with `/rsmenu cooldown 0-60`.
- `/rsmenu show`, `/rsmenu hide`, `/rsmenu reset`, and `/rsmenu help` commands.
- Screen clamping, position recovery, and protection against consecutive message repetition.
- Input validation and a simulated WoW API test suite.
- MIT license.

### Changed

- Reworked the addon around WoW's private addon namespace.
- Consolidated the interface into one menu and made category creation data-driven.
- Made ElvUI an optional dependency and isolated styling failures from core behavior.
- Expanded the user and development documentation.

### Fixed

- Fixed message tables and helper functions being inaccessible across Lua files.
- Fixed `UI.lua` failing during load because it referenced private functions from `Core.lua`.
- Fixed duplicate creation of the named menu frame.
- Fixed unreadable unstyled buttons by using the standard Blizzard button template.
- Fixed misleading successful-load messages being printed before initialization completed.

## 0.1.0 - 2026-08-21

### Added

- Initial Lost Tank, Low DPS, and No Threat emotes.
- Movable menu, slash commands, and basic ElvUI styling.
