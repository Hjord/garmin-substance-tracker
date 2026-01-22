# OpenCaffeineTracker - Implementation Tasks

## Overview

This document tracks implementation progress for the OpenCaffeineTracker Garmin Connect IQ app.

**Status Legend:**
- [ ] Not started
- [~] In progress
- [x] Complete
- [!] Blocked

---

## Phase 1: Project Setup

### 1.1 Initialize Connect IQ Project
- [ ] Create new Connect IQ project via SDK
- [ ] Configure `manifest.xml` with app metadata
  - App name: "Open Caffeine Tracker"
  - App type: widget + glance
  - Supported devices (Forerunner 965, Fenix 7, Venu 3, etc.)
  - Required permissions (UserProfile for weight)
- [ ] Set up basic folder structure per spec
- [ ] Verify project builds and runs in simulator

### 1.2 Resource Setup
- [ ] Create coffee cup icon for glance view (PNG, multiple resolutions)
- [ ] Define color constants in resources
- [ ] Create initial strings.xml with app text
- [ ] Set up menu resources for Add and Settings menus

---

## Phase 2: Core Data Model

### 2.1 CaffeineModel Class
- [ ] Create `source/CaffeineModel.mc`
- [ ] Implement data storage functions:
  - [ ] `loadLogs()` - Load from Application.Storage
  - [ ] `saveLogs()` - Persist to Application.Storage
  - [ ] `addEntry(timestamp, mg)` - Add new caffeine entry
  - [ ] `removeLastEntry()` - Undo function
  - [ ] `pruneLogs()` - Remove entries older than 48h
- [ ] Implement settings storage:
  - [ ] `loadSettings()` - Load user preferences
  - [ ] `saveSettings()` - Persist preferences
  - [ ] Default values initialization

### 2.2 Pharmacokinetic Calculations
- [ ] Implement decay formula: `calculateRemaining(dosage, elapsedHours, halfLife)`
- [ ] Implement `getCurrentLevel()` - Sum of all active caffeine
- [ ] Implement `getLevelAtTime(timestamp)` - Level at any point in time
- [ ] Implement `getConcentration(totalMg)` - Convert to mg/l using weight
- [ ] Implement `getSleepSafeTime()` - When level drops below threshold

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
- [ ] Create `source/GlanceView.mc`
- [ ] Register glance in app initialization
- [ ] Implement `onUpdate(dc)`:
  - [ ] Draw coffee cup icon (left side)
  - [ ] Draw current level text ("Caffeine - X.Xmg/l")
  - [ ] Draw horizontal gauge bar
    - [ ] Green fill portion (current level)
    - [ ] Red portion (above safe threshold)
    - [ ] Border/outline
    - [ ] Threshold tick marker

### 3.2 Glance Data Binding
- [ ] Connect GlanceView to CaffeineModel
- [ ] Ensure view refreshes appropriately
- [ ] Test in simulator glance mode

---

## Phase 4: Main Graph View

### 4.1 CaffeineView Setup
- [ ] Create `source/CaffeineView.mc`
- [ ] Create `source/CaffeineDelegate.mc` (input handler)
- [ ] Register as main app view
- [ ] Set up 1-minute update timer for graph refresh

### 4.2 Graph Drawing - Axes & Grid
- [ ] Calculate graph bounds (margins for header text, axis labels)
- [ ] Draw X-axis with hour labels (0h, 4h, 8h, 12h, 16h, 20h, 24h)
- [ ] Draw Y-axis scale (implicit, based on max threshold)
- [ ] Draw vertical grid lines (every 4 hours)
- [ ] Draw horizontal reference lines:
  - [ ] Red line at "Max" threshold with label
  - [ ] Green line at "Opt/Sleep" threshold with label

### 4.3 Graph Drawing - Caffeine Curve
- [ ] Generate historical data points array:
  - [ ] Calculate level at each hour for past 24h
  - [ ] Include "jump" points at intake timestamps
- [ ] Draw solid orange line for historical curve
- [ ] Generate future projection points:
  - [ ] Calculate decay from now until 24h mark
- [ ] Draw dotted orange line for projection
- [ ] Draw blue vertical line at current time

### 4.4 Graph Drawing - Header Info
- [ ] Display current caffeine level text (top area)
- [ ] Display sleep-safe projection ("Below X.X mg/l at HH:MM")
- [ ] Handle edge case: already below threshold

### 4.5 Input Handling
- [ ] Implement `CaffeineDelegate.mc`
- [ ] Map Select button -> Open Add Menu
- [ ] Map Menu button -> Open Settings Menu
- [ ] Map Back button -> Exit to glance/widgets

---

## Phase 5: Add Caffeine Menu

### 5.1 Menu Structure
- [ ] Define menu in `resources/menus/addMenu.xml`
- [ ] Menu items: Espresso, Coffee, Tea, Soda, Energy Drink, Custom, Undo

### 5.2 AddMenuDelegate Implementation
- [ ] Create `source/AddMenuDelegate.mc`
- [ ] Handle preset selections:
  - [ ] Espresso (64mg)
  - [ ] Coffee (95mg)
  - [ ] Tea (47mg)
  - [ ] Soda (40mg)
  - [ ] Energy Drink (150mg)
- [ ] Implement Custom amount picker (NumberPicker)
- [ ] Implement Undo Last Entry
- [ ] Refresh main view after add
- [ ] Provide haptic/visual feedback on add

---

## Phase 6: Settings Menu

### 6.1 Settings Menu Structure
- [ ] Define menu in `resources/menus/settingsMenu.xml`
- [ ] Menu items: Metabolism, Sleep Threshold, Max Threshold, Units, Clear Data

### 6.2 SettingsMenuDelegate Implementation
- [ ] Create `source/SettingsMenuDelegate.mc`
- [ ] Metabolism Speed picker (3h - 7h slider/picker)
- [ ] Sleep Threshold picker (number input)
- [ ] Max Threshold picker (number input)
- [ ] Display Units toggle (mg vs mg/l)
- [ ] Clear All Data with confirmation dialog

### 6.3 Settings Persistence
- [ ] Save settings immediately on change
- [ ] Reload model when settings change
- [ ] Refresh views after settings change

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
