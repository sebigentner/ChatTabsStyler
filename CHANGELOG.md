# Changelog

## v1.0.4
- Keep unread whisper/alert tabs visible and glowing (`FCF_StartAlertFlash` / `FCF_StopAlertFlash`) even when `inactiveAlpha` is `0` or **Show Tabs Only on Mouseover** is enabled.

## v1.0.3
- Added new built-in **Clean** preset (sharp, borderless dark active tab with `DORISPP` typography).
- Styled **Quick Presets** and custom preset buttons as live-rendered chat tabs, and added an interactive **Live Preview** strip showing Active, Hover, and Inactive states on mouseover.
- Fixed custom preset buttons failing to render due to a nil reference during button creation.
- Fixed **Show Tabs Only on Mouseover** fade-out conflicts with Blizzard's `UIFrameFade` (`FCF_FadeInChatFrame` / `FCF_FadeOutChatFrame`), initial `lastHoveredTime` fade-in glitch, and unnecessary full-style refreshes during fade ticks.
- Polished Options panel spacing across all 4 tabs and unified section headers and dropdowns with the Warcraft gold/bronze palette.

## v1.0.2
- Updated `usecase-options.jpg` showcase graphic to display accurate built-in preset names.

## v1.0.1
- Added automatic font discovery via **LibSharedMedia-3.0** (`OptionalDeps: LibSharedMedia-3.0`) with a scrollable font dropdown.
- Removed the **Blizzard Default** preset button from Quick Presets.
- Updated `README.md` pitch and showcase graphics.

## v1.0.0
- Initial release of **ChatTabsStyler** for WoW Forever (`16001`).
- Organized settings into 4 Warcraft-styled tabs: **Presets & Look**, **Spacing & Size**, **Font & Colors**, and **Behavior & Fade**.
- Added 5 built-in presets: **Modern Flat**, **Minimalist**, **Frosted Glass**, **Class Accent**, and **Shadow**.
- Added **Custom Presets**: save, update, and delete your own tab themes directly in the Quick Presets grid.
- Added full typography controls: built-in WoW fonts + bundled **Doris PP**, font size, outline, drop shadow, and **Left / Center / Right** text alignment.
- Added toggleable background, border, and drop shadow controls (automatically disabling dependent sliders and swatches when turned off), plus independent color pickers with alpha.
- Added spacing & sizing controls: tab height, minimum width, spacing between tabs, left/right padding, vertical text offset, and outer margins (top, bottom, left, right).
- Added auto-scaling tabs for larger text sizes, mouseover-only tab fade with configurable delay, chat message fade timer (`5`–`300`s), and unread glow toggle.
- Added a quick **Style Chat Tabs** button inside Blizzard's Chat Settings window and slash commands `/cts` / `/chattabsstyler`.
- Localized for all 11 official WoW client locales.
