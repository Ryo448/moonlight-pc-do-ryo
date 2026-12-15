---
name: Moonlight Velvet
description: Desktop design system for the Moonlight Velvet streaming client.
colors:
  canvas: "#120E13"
  surface: "#1E1720"
  raised: "#271E2A"
  hover: "#332737"
  outline: "#382C3B"
  focus: "#F07887"
  primary: "#A62E3F"
  primary-hover: "#B2384A"
  material-primary: "#C84B5B"
  wine: "#4B1C25"
  wine-outline: "#6B3946"
  on-wine: "#FFE8EC"
  text: "#F5EEF0"
  muted: "#C7B8BF"
  amber: "#E5B887"
  amber-surface: "#3B2B1E"
typography:
  brand-title:
    fontSize: "18px"
    fontWeight: 600
  empty-title:
    fontSize: "32px"
    fontWeight: 600
  host-title:
    fontSize: "19px"
    fontWeight: 600
  host-state:
    fontSize: "13px"
  app-title:
    fontSize: "15px"
    fontWeight: 600
  app-state:
    fontSize: "12px"
    fontWeight: 600
  profile-values:
    fontFamily: "Consolas, monospace"
    fontSize: "13px"
rounded:
  state-label: "7px"
  menu-item: "8px"
  poster: "10px"
  button: "11px"
  profile: "12px"
  menu: "14px"
  card: "16px"
  dialog: "20px"
spacing:
  small: "8px"
  compact-gutter: "12px"
  group-gap: "16px"
  group-padding: "18px"
  wide-gutter: "28px"
components:
  toolbar-button:
    backgroundColor: "{colors.raised}"
    textColor: "{colors.text}"
    rounded: "{rounded.button}"
    height: "42px"
  toolbar-button-emphasized:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.text}"
    rounded: "{rounded.button}"
    height: "42px"
  toolbar-button-emphasized-hover:
    backgroundColor: "{colors.primary-hover}"
  context-menu:
    backgroundColor: "{colors.raised}"
    textColor: "{colors.text}"
    rounded: "{rounded.menu}"
    padding: "6px"
    width: "242px"
  settings-category-menu:
    backgroundColor: "{colors.raised}"
    textColor: "{colors.text}"
    rounded: "{rounded.menu}"
    padding: "6px"
    width: "308px"
  streaming-profile:
    backgroundColor: "{colors.wine}"
    textColor: "{colors.on-wine}"
    rounded: "{rounded.profile}"
    height: "44px"
  host-card:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text}"
    rounded: "{rounded.card}"
    height: "116px"
  app-card:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text}"
    rounded: "{rounded.card}"
    width: "184px"
    height: "274px"
  running-label:
    backgroundColor: "{colors.wine}"
    textColor: "{colors.on-wine}"
    typography: "{typography.app-state}"
    rounded: "{rounded.state-label}"
    padding: "6px"
  settings-group:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text}"
    rounded: "{rounded.card}"
    padding: "{spacing.group-padding}"
  dialog:
    backgroundColor: "{colors.raised}"
    textColor: "{colors.text}"
    rounded: "{rounded.dialog}"
    padding: "20px"
---

# Moonlight Velvet design system

## Overview

**Creative North Star: "Velvet Screening Room"**

Moonlight Velvet carries the companion Android app’s crimson blood-moon emblem and nocturnal plum palette into the Qt Quick desktop client. A compact toolbar gives the host list, app library, and settings a shared frame. Inside that frame, host names and connection states lead the Computers view, while the app library gives box art the largest area on each card.

**Key Characteristics:**

- Shared blood-moon emblem for the toolbar, host discovery, and the app artwork fallback.
- Tonal plum surfaces with thin outlines and a brighter pink focus border.
- A live summary of the configured resolution, frame rate, and bitrate.
- Visible options buttons on host and app cards, with menu-key and secondary-click access.

## Colors

### Primary

Crimson fills emphasized toolbar actions. Wine fills the streaming profile, the tile of an online paired host, and the running-app label. Pink marks keyboard focus, online host text, settings headings, and the available-update dot. Qt Quick Controls use the companion crimson as the default Material primary and pink as the default Material accent.

### Secondary

Amber text and its darker tile surface identify an online host awaiting pairing. The lock icon and **Unpaired** label carry the state alongside the color.

### Neutral

The canvas sets the window background. Surface plum carries cards and the toolbar, raised plum carries menus and dialogs, and hover plum highlights regular toolbar actions and menu rows. Warm near-white is the main foreground. Muted pink-gray supports the section title, empty-state guidance, and offline or checking host states.

## Typography

Labels inherit the Qt Quick Controls font. Semibold type distinguishes the product name, empty-state headings, settings group headings, and host and app titles. Host status is smaller and secondary to the name. The 13 px profile readout uses Consolas on Windows and the platform monospace family elsewhere. Long card names elide in the layout and receive a full-name tooltip on hover or highlight.

## Layout

- The 68 px toolbar places Back and the brand at the leading edge and Add PC, Jump to category, Settings, and More options at the trailing edge as applicable. At window widths below 700 px, toolbar Add PC becomes icon-only. The Computers section label is hidden below 580 px. Where Back is available, the moon mark is hidden below 520 px.
- The toolbar, profile, host grid, app grid, and settings use a 12 px compact gutter and switch to 28 px at 780 px. The profile appears on Computers, library, and Settings screens at window heights of 450 px and above. Its values follow current preferences, with bitrate shown in Mbps to one decimal place using the current locale.
- The host grid computes one to four columns from the available width, with a 320 px column target and a 400 px cell cap. The library wraps fixed 196 × 286 px cells as space allows. Cards are 12 px smaller than their cells on each axis. The discovery emblem uses 80 px below a 360 px grid height and 138 px from 360 px upward.
- Settings uses one centered column up to 720 px wide. At a page width of 1040 px or more, it uses two equal columns across up to 1344 px, with a 16 px gap. Basic, Audio, Host, and UI Settings occupy the first column, followed by Input, Gamepad, and Advanced Settings in the second column or the lower part of the single-column layout.

## Elevation & Depth

Layering comes from plum tones and 1 px outlines. Cards rise one tone on hover and fill with wine when pressed. Keyboard focus or grid selection increases the card border to 2 px and switches it to pink. Centered modal dialogs use the raised surface and dim the canvas behind them.

## Shapes

Cards and settings groups take the 16 px corner. Poster wells use a 10 px corner shape, and running and hidden labels use a 7 px corner. Toolbar buttons use an 11 px corner. Menus and dialogs have larger corners than their inner controls.

## Components

### Toolbar and menus

Toolbar buttons use dark plum at rest and crimson for Add PC or the active Settings destination. The standard icon button has a 42 × 42 px footprint and an accessible name and tooltip where it appears without a visible label. The toolbar’s More options menu groups Help, Discord, available upstream update, and version information as applicable. Menus move focus to their first available item when opened from a focused control.

### Streaming profile

A wine ribbon shows a pink indicator and the **Streaming profile** label on the left, with resolution, FPS, and Mbps aligned to the right. The values come from streaming preferences, so changes in Settings are reflected immediately in the readout.

### Host cards and discovery

A device tile precedes the host name and the **Checking…**, **Unpaired**, **Online**, or **Offline** text. A spinner occupies the tile during checking. Online paired hosts open their app library, while online unpaired hosts start PIN pairing. The trailing More options button exposes status and applicable actions such as Wake PC, Test Network, Rename PC, Delete PC, and View Details. The empty grid centers the moon mark, discovery guidance, and Add PC action.

### App library

The poster sits above the app title with More options in its upper corner. The raised poster well shows the blood-moon mark while artwork is unavailable or the server supplied placeholder art. A label over the lower corner identifies a running or hidden app when applicable. The context menu carries launch or resume, quit, direct launch, and visibility actions as applicable.

### Settings and dialogs

Settings group titles share the pink focus color. **Jump to category** stays in the toolbar as settings scroll, with a text label at window widths of 780 px and above. The menu lists all seven groups and moves focus and scroll position to the chosen section. Preference fields use Qt Quick Controls Material. The manual Add PC dialog focuses its address field on open and returns focus to the page when closed.

### Motion

Newly shown pages fade in over 140 ms with an OutCubic ease. Menus fade in over 120 ms, toolbar fills transition over 100 ms, and settings scrolls to a category or focused control over 100 ms.

## Do's and Don'ts

- Do use the shared blood-moon image in the toolbar, discovery view, and app artwork fallback.
- Do keep pairing and availability explicit in text even when a state also has a color or icon.
- Do expose card actions through the visible options control and the card’s keyboard or gamepad context action.
