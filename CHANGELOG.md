# Changelog

All notable changes to PvP Tooltip will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).


## [2026.12.17] - 2026-12-17

### Fixed
- PvP info now appears as soon as you hover a player. Before, it could be missing at first, and on some frames, such as the health bar of your own player frame, it never appeared.
- Fixed Lua errors and wrongly sized rating bars in the tooltip panel when the game restricts tooltip information ("secret" values).

---

**Support:** [Discord](https://discord.gg/A5N6KEgbCc) · [GitHub Issues](https://github.com/PvPTooltip/PvPTooltip/issues)

Happy PvP hunting! 🗡️⚔️

## [2026.12.08] - 2026-12-08

### Changed
- Updated addon compatibility for WoW 12.1.7 (Interface `120107`).

---

**Support:** [Discord](https://discord.gg/A5N6KEgbCc) · [GitHub Issues](https://github.com/PvPTooltip/PvPTooltip/issues)

Happy PvP hunting! 🗡️⚔️

## [2026.11.18] - 2026-11-18

### Added
- **Public API for other addons**: `PvPTooltip.API.GetRating(name, realm, bracket[, specId])`
  returns current rating, all-time best, season best, games played and win rate for
  2v2, 3v3, RBG, Solo Shuffle and Blitz (per spec for Shuffle and Blitz).
  `PvPTooltip.API.IsReady()` and `PvPTooltip.API.version` let addons detect it.
  See the README's **Developer API** section.

### Changed
- Settings → General → **Enable PvPTooltip** now explains that turning it off hides
  PvPTooltip's tooltip lines while addons using the API keep working.

### Deprecated
- 

### Removed
- 

### Fixed
- 

### Security
-

---

**Support:** [Discord](https://discord.gg/A5N6KEgbCc) · [GitHub Issues](https://github.com/PvPTooltip/PvPTooltip/issues)

Happy PvP hunting! 🗡️⚔️

## [2026.10.14.2] - 2026-10-14

### Added
- Four tooltip layouts: **Panel** with column headers and a rating bar per bracket
  (fill = current rating, tick = personal best), **Compact** (one line per bracket),
  **Sections**, and **Classic** (the original look).
- Settings → General → **Tooltip layout** to switch between them, with live preview.
- Spec icons on Solo Shuffle and Blitz rows; the hovered player's other specs are dimmed.
- Layout usage is reported through Wago Analytics for Wago App users
  (opt out in the Wago App settings).

### Changed
- Panel is the new default layout. Pick **Classic** in `/pvpt` to keep the old look.
- Columns are now named Current / Best / Played / Win%.

### Deprecated
- 

### Removed
- 

### Fixed
- 

### Security
-

---

**Support:** [Discord](https://discord.gg/A5N6KEgbCc) · [GitHub Issues](https://github.com/PvPTooltip/PvPTooltip/issues)

Happy PvP hunting! 🗡️⚔️

## [2026.10.14] - 2026-10-14

### Changed
- Updated addon compatibility for WoW 12.1.5 (Interface `120105`).

---

**Support:** [Discord](https://discord.gg/A5N6KEgbCc) · [GitHub Issues](https://github.com/PvPTooltip/PvPTooltip/issues)

Happy PvP hunting! 🗡️⚔️

## [2026.10.10] - 2026-10-10

### Added
- Total RP 3 support: PvP ratings now appear at the bottom of TRP3 profile tooltips instead of disappearing with the default tooltip (#5).
- Settings → Integrations → **Show in Total RP 3 tooltips** to turn this off (only shown when TRP3 is installed).

### Changed
- 

### Deprecated
- 

### Removed
- 

### Fixed
- 

### Security
-

---

**Support:** [Discord](https://discord.gg/A5N6KEgbCc) · [GitHub Issues](https://github.com/PvPTooltip/PvPTooltip/issues)

Happy PvP hunting! 🗡️⚔️

## [1.0.1] - 2026-08-12

### Added
- 

### Changed
- Support for World of Warcraft 12.1

### Deprecated
- 

### Removed
- 

### Fixed
- 

### Security
-

---

**Support:** [Discord](https://discord.gg/A5N6KEgbCc) · [GitHub Issues](https://github.com/PvPTooltip/PvPTooltip/issues)

Happy PvP hunting! 🗡️⚔️

## [Unreleased]

### Added
- Initial release of PvP Tooltip addon
- Comprehensive PvP information display in player tooltips
- Support for EU and US regions with daily-updated databases
- Color-coded rating system for instant skill assessment
- Season statistics including games played and win rates
- Cross-realm and cross-faction player lookup
- Zero-configuration installation and usage

### Changed
- N/A

### Deprecated
- N/A

### Removed
- N/A

### Fixed
- N/A

### Security
- N/A
