# Garmin Substance Tracker - Implementation Tasks

## Overview

This document tracks implementation progress for the Garmin Substance Tracker Garmin Connect IQ app.

**Status Legend:**
- [ ] Not started
- [~] In progress
- [x] Complete
- [!] Blocked

---

## Phase 1: Project Setup

### 1.1 Initialize Connect IQ Project
- [x] Create new Connect IQ project via SDK
- [x] Configure `manifest.xml` with app metadata
  - App name: "Garmin Substance Tracker"
  - App type: widget + glance
  - Supported devices (Forerunner 965, Fenix 7, Venu 3, etc.)
  - Required permissions (UserProfile for weight)
- [x] Set up basic folder structure per spec
- [x] Verify project builds and runs in simulator

### 1.2 Resource Setup
- [x] Create coffee cup icon for glance view (programmatic drawing)
- [x] Define color constants in resources (in source files)
- [x] Create initial strings.xml with app text
- [x] Set up menu resources for Add and Settings menus (programmatic)

---

## Phase 2: Core Data Model

### 2.1 CaffeineModel Class
- [x] Create `source/CaffeineModel.mc`
- [x] Implement data storage functions:
  - [x] `loadLogs()` - Load from Application.Storage
  - [x] `saveLogs()` - Persist to Application.Storage
  - [x] `addEntry(timestamp, mg)` - Add new caffeine entry
  - [x] `removeLastEntry()` - Undo function
  - [x] `pruneLogs()` - Remove entries older than 48h
- [x] Implement settings storage:
  - [x] `loadSettings()` - Load user preferences
  - [x] `saveSettings()` - Persist preferences
  - [x] Default values initialization

### 2.2 Pharmacokinetic Calculations
- [x] Implement decay formula: `calculateRemaining(dosage, elapsedHours, halfLife)`
- [x] Implement `getCurrentLevel()` - Sum of all active caffeine
- [x] Implement `getLevelAtTime(timestamp)` - Level at any point in time
- [x] Implement `getConcentration(totalMg)` - Convert to mg/l using weight
- [x] Implement `getSleepSafeTime()` - When level drops below threshold

### 2.3 Unit Tests for Model
- [ ] Create `source/tests/CaffeineModelTest.mc` (or test harness)
- [ ] Test: 100mg decays to 50mg after 1 half-life
- [ ] Test: Multiple entries sum correctly
- [ ] Test: Sleep safe time calculation accuracy
- [ ] Test: Log pruning works correctly
- [ ] Test: Edge case - no entries returns 0

---

## Phase 3: Glance View

### 3.1 GlanceView Implementation
- [x] Create `source/GlanceView.mc`
- [x] Register glance in app initialization
- [x] Implement `onUpdate(dc)`:
  - [x] Draw coffee cup icon (left side)
  - [x] Draw current level text ("Caffeine - X.Xmg/l")
  - [x] Draw horizontal gauge bar
    - [x] Green fill portion (current level)
    - [x] Red portion (above safe threshold)
    - [x] Border/outline
    - [x] Threshold tick marker

### 3.2 Glance Data Binding
- [x] Connect GlanceView to CaffeineModel
- [x] Ensure view refreshes appropriately
- [ ] Test in simulator glance mode

---

## Phase 4: Main Graph View

### 4.1 CaffeineView Setup
- [x] Create `source/CaffeineView.mc`
- [x] Create `source/CaffeineDelegate.mc` (input handler)
- [x] Register as main app view
- [x] Set up 1-minute update timer for graph refresh

### 4.2 Graph Drawing - Axes & Grid
- [x] Calculate graph bounds (margins for header text, axis labels)
- [x] Draw X-axis with hour labels (0h, 4h, 8h, 12h, 16h, 20h, 24h)
- [x] Draw Y-axis scale (implicit, based on max threshold)
- [x] Draw vertical grid lines (every 4 hours)
- [x] Draw horizontal reference lines:
  - [x] Red line at "Max" threshold with label
  - [x] Green line at "Opt/Sleep" threshold with label

### 4.3 Graph Drawing - Caffeine Curve
- [x] Generate historical data points array:
  - [x] Calculate level at each hour for past 24h
  - [x] Include "jump" points at intake timestamps
- [x] Draw solid orange line for historical curve
- [x] Generate future projection points:
  - [x] Calculate decay from now until 24h mark
- [x] Draw dotted orange line for projection (yellow color)
- [x] Draw blue vertical line at current time

### 4.4 Graph Drawing - Header Info
- [x] Display current caffeine level text (top area)
- [x] Display sleep-safe projection ("Below X.X mg/l at HH:MM")
- [x] Handle edge case: already below threshold

### 4.5 Input Handling
- [x] Implement `CaffeineDelegate.mc`
- [x] Map Select button -> Open Add Menu
- [x] Map Menu button -> Open Settings Menu
- [x] Map Back button -> Exit to glance/widgets

---

## Phase 5: Add Caffeine Menu

### 5.1 Menu Structure
- [x] Define menu in `resources/menus/addMenu.xml` (programmatic Menu2)
- [x] Menu items: Espresso, Coffee, Tea, Soda, Energy Drink, Undo

### 5.2 AddMenuDelegate Implementation
- [x] Create `source/AddMenuDelegate.mc`
- [x] Handle preset selections:
  - [x] Espresso (64mg)
  - [x] Coffee (95mg)
  - [x] Tea (47mg)
  - [x] Soda (40mg)
  - [x] Energy Drink (150mg)
- [ ] Implement Custom amount picker (NumberPicker) - deferred
- [x] Implement Undo Last Entry
- [x] Refresh main view after add
- [x] Provide haptic/visual feedback on add

---

## Phase 6: Settings Menu

### 6.1 Settings Menu Structure
- [x] Define menu in `resources/menus/settingsMenu.xml` (programmatic Menu2)
- [x] Menu items: Metabolism, Sleep Threshold, Max Threshold, Units, Clear Data

### 6.2 SettingsMenuDelegate Implementation
- [x] Create `source/SettingsMenuDelegate.mc`
- [x] Metabolism Speed picker (cycle through presets)
- [x] Sleep Threshold picker (cycle through presets)
- [x] Max Threshold picker (cycle through presets)
- [x] Display Units toggle (mg vs mg/l)
- [x] Clear All Data with confirmation dialog

### 6.3 Settings Persistence
- [x] Save settings immediately on change
- [x] Reload model when settings change
- [x] Refresh views after settings change

---

## Phase 7: Polish & Edge Cases

### 7.1 Display Compatibility
- [ ] Test on multiple screen sizes in simulator:
  - [ ] 240x240 (older devices)
  - [ ] 260x260 (Forerunner 255)
  - [ ] 280x280 (Forerunner 965)
  - [ ] 416x416 (Venu 2)
- [ ] Adjust font sizes for readability
- [ ] Handle text truncation gracefully

### 7.2 Edge Cases
- [ ] Empty state - no caffeine entries (show flat line at 0)
- [ ] First launch - initialize defaults cleanly
- [ ] Max entries limit - ensure no memory overflow
- [ ] Missing user weight - use default (70kg)
- [ ] Very high caffeine amounts - graph scaling

### 7.3 Performance Optimization
- [ ] Profile memory usage
- [ ] Cache curve calculations
- [ ] Minimize allocations in draw loops
- [ ] Ensure smooth 1-minute updates

---

## Phase 8: Final Testing & Release

### 8.1 Simulator Testing
- [ ] Full workflow test: add -> view -> settings -> clear
- [ ] Glance view displays correctly
- [ ] Graph updates over time (use time simulation)
- [ ] All menu options function correctly

### 8.2 Device Testing (if hardware available)
- [ ] Test on physical Garmin device
- [ ] Verify touch/button inputs
- [ ] Check battery impact
- [ ] Verify data persistence across reboots

### 8.3 Release Preparation
- [ ] Final code review
- [ ] Update manifest with version 1.0.0
- [ ] Create app store screenshots
- [ ] Write app store description
- [ ] Build release package (.iq file)

---

## Task Summary

| Phase | Description              | Tasks | Complete |
|-------|--------------------------|-------|----------|
| 1     | Project Setup            | 8     | 0        |
| 2     | Core Data Model          | 16    | 0        |
| 3     | Glance View              | 9     | 0        |
| 4     | Main Graph View          | 18    | 0        |
| 5     | Add Caffeine Menu        | 10    | 0        |
| 6     | Settings Menu            | 9     | 0        |
| 7     | Polish & Edge Cases      | 12    | 0        |
| 8     | Final Testing & Release  | 11    | 0        |
| **Total** |                      | **93**| **0**    |

---

## Notes

- Update this file as tasks are completed
- Mark blockers with [!] and add notes
- Add new tasks as discovered during implementation
