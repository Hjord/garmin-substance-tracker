# GarminSubstanceTracker

> **A modular, privacy-focused substance tracker for Garmin devices.**

GarminSubstanceTracker is a generic pharmacokinetic tracking engine for Garmin Connect IQ. While primarily designed for **Caffeine**, its flexible architecture supports multiple "flavors," allowing it to model different substances with distinct decay profiles (e.g., **Alcohol**).

It runs entirely on-device, respecting user privacy while providing advanced metabolic modeling, historical logging, and real-time visualization.

## 🚀 Key Features

-   **Pharmacokinetic Modeling**:
    -   **Exponential Decay**: Models substances like Caffeine using half-life calculations.
    -   **Linear Elimination**: Models substances like Alcohol using zero-order elimination kinetics (Widmark formula).
-   **Flavor System**: A build-time configuration system to generate distinct applications (Caffeine Tracker vs. Alcohol Tracker) from a single codebase.
-   **Visualizations**:
    -   Real-time body load graph.
    -   "Sleep Safe" time predictions.
    -   Daily intake stats and stimulation duration.
-   **Glance Support**: View current levels and status directly from the watch face loop.
-   **Privacy First**: No Bluetooth, no internet, no cloud. All data is stored locally in `Toybox.Application.Storage`.

## 🛠️ Architecture

The project follows a standard **Model-View-Delegate (MVC)** pattern, enhanced with a "Flavor" system for code reuse.

### The Flavor System
The core logic resides in `source/`, but configuration and specific resources live in `flavors/<flavor_name>/`.
The `monkey.jungle` file dynamically includes the correct flavor paths based on the build configuration.

-   **`source/SubstanceModel.mc`**: The physics engine. It handles:
    -   `DECAY_MODE`: Swaps between `:exponential` (Half-life) and `:linear` (Elimination rate).
    -   `calculateRemaining()`: The core math function.
    -   `getDrinkAmount()`: Normalizes inputs (e.g., converting "Espresso" to 64mg, or "Beer" to standard drink units).
-   **`flavors/*/Config.mc`**: Defines the substance constants (Half-life defaults, decay mode, drink menu presets, UI colors).

## 💻 Development Setup

### Prerequisites
-   **VS Code** with [Monkey C Extension](https://marketplace.visualstudio.com/items?itemName=garmin.monkey-c).
-   **Garmin Connect IQ SDK** (Manager installed via extension).
-   **Java Runtime Environment** (required by the SDK).

### Build System
This project uses **PowerShell** scripts to abstract the complexity of `monkeyc` and `monkeydo`.

**1. Build & Run (Simulator)**
Compiles the app and pushes it to the simulator.
```powershell
.\run.ps1
.\run.ps1 -Device venu3s
.\run.ps1 -Device epix2
```
*By default, this builds the **Caffeine** flavor.*

**2. Build Only**
Compiles the `.prg` binary to `bin/`. Useful for CI/CD or release packaging.
```powershell
.\build.ps1
.\build.ps1 -Device venu3s
.\build.ps1 -Device epix2
```

### Building Different Flavors
To build a specific flavor (e.g., Alcohol), you currently need to modify the `monkey.jungle` or use the command line manually. The `monkey.jungle` is set up with "barrel" like paths:

```properties
# monkey.jungle
base.sourcePath = source;flavors/caffeine/source
base.resourcePath = resources;flavors/caffeine/resources
```
*To switch to Alcohol, update the paths in `monkey.jungle` to point to `flavors/alcohol/...`*

## ⚙️ Configuration

The application is highly configurable via `source/Config.mc` (specifically the flavor-specific version).

**Key Constants in `Config.mc`:**
-   `DECAY_MODE`: `:exponential` or `:linear`.
-   `DEFAULT_HALF_LIFE`: For caffeine (e.g., 5.0 hours).
-   `DEFAULT_ELIMINATION_RATE`: For linear substances.
-   `DRINK_MENU`: Array of presets (Name, Amount, Icon).
-   `THRESHOLD_DEFAULTS`: Default values for "Sleep Safe" and "Max Daily" warnings.

## 🤝 Contributing

Contributions are welcome! Please follow the standard **Monkey C** coding conventions:
-   **Classes**: PascalCase
-   **Functions/Variables**: camelCase
-   **Constants**: UPPER_SNAKE_CASE
-   **Indentation**: 4 Spaces

## 📄 License

This project is open-source and available under the **MIT License**.
