# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.3.4] - 2026-06-09

### Fixed

- Synced lockfile; removed unused code from example app

### Documentation

- Documented `collapsable={false}` requirement for screens rendered inside `LiquidGlassTabView` / `createLiquidGlassTabNavigator`

## [0.3.3] - 2026-06-08

### Changed

- Internal dependency updates and contributor stats refresh

## [0.3.2]

### Added

- `createLiquidGlassTabNavigator` — React Navigation drop-in replacement for `createBottomTabNavigator`
- `LiquidGlassTabView` — three-tier native tab view (iOS 26 SwiftUI → iOS 13-25 UITabBarController → JS fallback)
- `isLegacyGlassSupported` export for detecting UIBlurEffect availability on iOS 13–25

## [0.3.0]

### Added

- `LiquidGlassTabBar` — custom JS tab bar with draggable droplet pill, ripple animation, and magnify-on-grab
- `LiquidGlassContainerView` — native container for merging sibling glass elements (the morph effect)
- `LiquidGlassView` — single glass surface wrapping `UIGlassEffect` (iOS 26) or `UIBlurEffect` (iOS 13-25)
- `isLiquidGlassSupported` utility for runtime feature detection
- Spring / timing / none animation config on `LiquidGlassTabBar`
- `dragSnapThreshold`, `pillBorderRadius`, `effect`, `tintColor`, `activeTintColor`, `colorScheme` props
- 3-tier fallback: iOS 26 liquid glass → iOS 13–25 blur effect → plain JS row on Android

---

For the full list of commits see the [GitHub releases page](https://github.com/Kashifstar151/rn-liquid-glass-bottom-tabs/releases).
