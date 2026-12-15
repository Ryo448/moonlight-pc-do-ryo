# Product

<!-- impeccable:product-schema 1 -->

## Platform

desktop (Qt Quick / QML)

## Users

PC owners using a Windows, macOS, Linux, or supported embedded client to stream games and desktop apps from a compatible host.

## Product Purpose

Moonlight connects to compatible PCs, lets users pair with hosts, browse available apps, and stream them over a local network or the internet.

## Positioning

The client provides low-latency remote play and desktop access from PCs running NVIDIA GameStream or Sunshine.

## Operating Context

- Desktop users operate the client with mouse, keyboard, and gamepad.
- Core workflows include discovering or manually adding a host, pairing, browsing and launching host apps, adjusting stream preferences, and controlling an active stream.

## Capabilities and Constraints

- Existing Qt Quick / QML desktop application with keyboard and gamepad navigation.
- Preserve host discovery, manual host entry, pairing, wake-on-LAN, app browsing, stream launch and control, settings, CLI integration, and platform-specific behavior.
- Reorganize navigation and menus while preserving the existing product workflows.

## Brand Commitments

- Product name for this fork: Moonlight Velvet.
- Use the same crimson blood-moon emblem and visual identity as the companion Android app at `C:\Users\marya\Desktop\Pastas\Projetos\moonlight-do-ryo`.
- Keep the companion app's palette and logo recognizable in the desktop adaptation.

## Evidence on Hand

- Desktop implementation in `app/gui` and shared Moonlight streaming code.
- Android reference identity in the companion app's `PRODUCT.md`, `DESIGN.md`, and launcher resources.
- No external product claims or testimonials are provided.

## Product Principles

1. Make connecting to a host and launching a game straightforward.
2. Keep host status and stream settings easy to scan.
3. Preserve keyboard, mouse, and gamepad operation.
4. Keep active streaming controls unobtrusive.
