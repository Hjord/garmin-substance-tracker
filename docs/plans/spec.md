# GarminSubstanceTracker - Specification

## Overview

A native Garmin Connect IQ widget/app that tracks real-time caffeine levels in the body using pharmacokinetic modeling. The app visualizes caffeine decay over time and predicts when levels will drop below a user-defined "sleep-safe" threshold.

**Goal:** Clone the functionality of the existing "Caffeine Tracker" Garmin app, implementing all "premium" features for free.

---

## Platform & Technology

- **Platform:** Garmin Connect IQ (Monkey C)
- **App Type:** Device App with Glance View
- **Target Devices:** Round-face Garmin watches (Forerunner, Fenix, Venu, etc.)
- **SDK:** Garmin Connect IQ SDK (already installed)

---

## Core Features

### 1. Caffeine Tracking Engine

#### Data Model
- **`caffeine_logs`**: Persistent array stored in `Application.Storage`
  - Format: `[ [timestamp, amount_mg], ... ]`
  - Auto-prune entries older than 48 hours to save memory
  
- **`user_settings`**: Dictionary in `Application.Storage`
  - `half_life_hours`: Float (default: 5.0, range: 3.0-7.0)
  - `sleep_threshold_mg`: Float (default: 50.0)
  - `max_threshold_mg`: Float (default: 400.0)
  - `show_concentration`: Boolean (mg/l vs mg display)

#### Pharmacokinetic Model
- **Decay Formula:** `Remaining = Dosage * (0.5 ^ (ElapsedHours / HalfLife))`
- **Total Level:** Sum of `Remaining` for all active logs at current time
- **Sleep Projection:** Solve for time `T` when `TotalLevel(T) < SleepThreshold`

#### Weight-Adjusted Concentration (mg/l)
- Fetch user weight from `Toybox.UserProfile`
- Volume of Distribution (Vd): ~0.6 L/kg
- Formula: `Concentration = TotalMg / (Weight_kg * 0.6)`

---

### 2. User Interface

#### 2.1 Glance View
A compact view for the widget loop.

**Layout:**
- **Left:** Coffee cup icon
- **Center:** 
  - Text: "Caffeine - X.Xmg/l" (or "XXXmg")
  - Horizontal gauge bar:
    - Green fill: Current level relative to max
    - Red section: Approaching/exceeding max threshold
    - Threshold marker tick

#### 2.2 Main Graph View
Full-screen interactive visualization.

**Graph Elements:**
- **X-Axis:** 24-hour timeline (0h to 24h, with current time marker)
- **Y-Axis:** Caffeine level (scaled to max threshold)
- **Grid:** Vertical lines every 4 hours, horizontal reference lines

**Curves & Lines:**
- **Orange Solid Line:** Historical caffeine curve (sawtooth pattern with decay)
- **Orange Dotted Line:** Future projection (decay from now)
- **Red Horizontal Line ("Max"):** Maximum safe threshold (e.g., 400mg or ~6.6mg/l)
- **Green Horizontal Line ("Opt"):** Sleep-safe threshold (e.g., 50mg or ~0.8mg/l)
- **Blue Vertical Line:** Current time indicator
- **Sleep Time Marker:** Time when level drops below sleep threshold

**Header Text:**
- Current level: "Caffeine X.XX mg/l"
- Projection: "Below X.X mg/l at HH:MM"

#### 2.3 Add Caffeine Menu
Accessed by pressing Select button on graph view.

**Preset Options:**
| Name          | Amount (mg) |
|---------------|-------------|
| Espresso      | 64          |
| Coffee        | 95          |
| Tea           | 47          |
| Soda          | 40          |
| Energy Drink  | 150         |
| Custom...     | (picker)    |

**Additional Options:**
- Undo Last Entry

#### 2.4 Settings Menu
Accessed via Menu button or long-press.

**Options:**
- **Metabolism Speed:** Slider (Slow 7h <-> Fast 3h, default 5h)
- **Sleep Threshold:** Number picker (mg)
- **Max Threshold:** Number picker (mg)
- **Display Units:** Toggle (mg vs mg/l)
- **Clear All Data:** Confirmation dialog

---

### 3. Notifications & Alerts

- **Sleep Warning:** Optional alert if caffeine level will still be above threshold at user's typical bedtime
- **Reminder Alerts:** (Future) Reminders for habitual intake times

---

### 4. Data Persistence

- All data stored via `Application.Storage`
- Data survives app restarts and watch reboots
- Export/sync via Garmin Connect (future consideration)

---

## Technical Constraints

### Memory Management
- Garmin devices have limited memory (~32KB-128KB depending on model)
- Prune old logs (>48h) automatically
- Use primitive arrays `[timestamp, mg]` instead of objects
- Minimize string allocations in draw loops

### Display Compatibility
- Support various screen sizes (240x240, 260x260, 280x280, 416x416, etc.)
- Use relative positioning (percentages) for layout
- Handle both round and semi-round displays

### Performance
- Graph calculations cached and updated once per minute
- Avoid heavy math in `onUpdate()` draw calls
- Pre-calculate projection curve points

---

## File Structure

```
GarminSubstanceTracker/
├── manifest.xml              # App manifest (permissions, devices)
├── resources/
│   ├── drawables/            # Icons (coffee cup, etc.)
│   ├── layouts/              # XML layouts (if used)
│   ├── menus/                # Menu definitions
│   ├── strings/              # Localized strings
│   └── settings/             # App settings schema
├── source/
│   ├── GarminSubstanceTrackerApp.mc    # Main app entry
│   ├── CaffeineModel.mc             # Core math/data model
│   ├── CaffeineView.mc              # Main graph view
│   ├── CaffeineDelegate.mc          # Input handler for main view
│   ├── GlanceView.mc                # Glance widget view
│   ├── AddMenuDelegate.mc           # Add caffeine menu handler
│   ├── SettingsMenuDelegate.mc      # Settings menu handler
│   └── Utils.mc                     # Helper functions
├── docs/
│   └── plans/
│       ├── spec.md           # This specification
│       └── task.md           # Implementation tasks
└── data/                     # Reference images
```

---

## Success Criteria

1. **Functional:** App correctly calculates and displays caffeine decay
2. **Visual:** Graph matches reference images (sawtooth curve, threshold lines)
3. **Usable:** Quick add presets work, settings persist
4. **Stable:** No crashes, handles edge cases (no data, max entries)
5. **Performant:** Smooth scrolling/updates, no lag on supported devices

---

## Out of Scope (for v1.0)

- Tracking other substances (alcohol, THC, etc.)
- Companion phone app
- Cloud sync/backup
- Watch face complications
- Multi-language support (English only for v1.0)

---

## References

- Original app: https://apps.garmin.com/apps/b9325e27-582a-4aeb-a3a5-963097915714
- Reddit discussion: https://old.reddit.com/r/Garmin/comments/1qic305/
- Garmin Connect IQ SDK: https://developer.garmin.com/connect-iq/
