# White-label Refactor Plan: “Substance Tracker”

## Goal
Separate **tracking logic** (logging, graphing, UI flows) from **substance-specific logic** (metabolism/decay, units, menus, naming). Use build-time “flavors” (via Garmin’s Jungle build system) to swap in substance definitions and resources.

## 1) Directory Structure
Reorganize to support multiple flavors while keeping shared logic/resources in one place:

```text
GarminSubstanceTracker/
├── source/                         # Shared logic (SubstanceModel, views/delegates)
├── resources/                      # Shared assets (fonts, layouts, common strings)
└── flavors/
    ├── caffeine/                   # Caffeine-specific overrides
    │   ├── source/Config.mc        # Exponential decay, mg units
    │   └── resources/strings/strings.xml
    └── alcohol/                    # Alcohol-specific overrides
        ├── source/Config.mc        # Linear decay, “standard drink” units
        └── resources/strings/strings.xml
```

## 2) Logic Abstraction (`SubstanceModel`)
Rename `CaffeineModel` → `SubstanceModel` and support two decay modes:

- **Exponential (e.g., caffeine/THC):** uses half-life  
  `remaining = dose * 0.5 ^ (elapsedTime / halfLife)`
- **Linear (e.g., alcohol):** uses an elimination rate  
  `remaining = dose - (rate * elapsedTime)`

## 3) Flavor Configuration (`Config.mc`)
Treat `Config.mc` as the definition of the substance for a flavor. Each flavor provides its own `Config.mc` defining:

- Decay mode (`:exponential` vs `:linear`)
- Units (e.g., `"mg"` vs `"Standard Drink"`)
- Menu presets / drink list

## 4) Build System
Create separate Jungle build files per flavor:

- `caffeine.jungle`: builds the caffeine version
- `alcohol.jungle`: builds the alcohol version

Example build command:

```powershell
.\build.ps1 -Flavor alcohol
```

## Next Steps (Execution Order)
If approved, execute in this order:

1. Create the directory structure (`flavors/caffeine`, `flavors/alcohol`).
2. Move `Config.mc` into the caffeine flavor folder.
3. Refactor `CaffeineModel` → `SubstanceModel` with both decay types.
4. Rename views/delegates to be substance-agnostic (e.g., `CaffeineView` → `TrackerView`).
5. Add an alcohol flavor config/resources as a proof of concept.

## Decision
Proceed with this plan?
