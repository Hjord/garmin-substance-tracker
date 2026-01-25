# GarminSubstanceTracker - Agent Instructions

This repository contains a Garmin Connect IQ application written in Monkey C.
These instructions are for AI agents operating in this codebase.

## 1. Project Overview & Tech Stack

- **Language**: Monkey C (`.mc` files).
- **Framework**: Garmin Connect IQ SDK.
- **Project Type**: Widget / Device App.
- **Manifest**: `manifest.xml` (defines permissions, device support, version).
- **Build Config**: `monkey.jungle` (defines source/resource paths).

**CRITICAL**: This is NOT a JavaScript/TypeScript/Node.js project.
- DO NOT attempt to run `npm`, `yarn`, or `pip`.
- DO NOT look for `package.json` or `node_modules`.
- DO NOT use `console.log` (use `System.println`).

## 2. Build & Run Commands

The project uses PowerShell scripts for build automation.

### Primary Commands
- **Build Only (Agents/CI)**:
  ```powershell
  .\build.ps1
  .\build.ps1 -Device venu3s
  .\build.ps1 -Device epix2
  ```
  This script compiles the project to `bin/GarminSubstanceTracker.prg` without launching the simulator. Useful for automated builds, testing, or CI/CD pipelines.

- **Build & Run (Simulator)**:
  ```powershell
  .\run.ps1
  .\run.ps1 -Device venu3s
  .\run.ps1 -Device epix2
  ```
  This script:
  1. Compiles the project using `monkeyc` (via `build.ps1`).
  2. Starts the Connect IQ Simulator (if not running).
  3. Pushes the `.prg` file to the simulator using `monkeydo`.

**Important**: Prefer `./run.ps1` for development. Agents can use `./build.ps1` for headless compilation. Manual `monkeyc` invocations are brittle across machines because SDK install paths, available simulator devices, and developer key locations vary.

### Manual SDK Commands (Reference)
If you need to construct a command manually (e.g., for a different device):

- **Build**:
  ```bash
  monkeyc -d fr955 -f monkey.jungle -o bin/GarminSubstanceTracker.prg -y <developer_key_path>
  ```

- **Run in Simulator**:
  ```bash
  monkeydo bin/GarminSubstanceTracker.prg fr955
  ```

- **Run Unit Tests**:
  *Note: Current codebase does not have tests, but if adding `(:test)` annotations:*
  ```bash
  monkeyc -r --unit-test -f monkey.jungle -o bin/test.prg -y <developer_key_path>
  monkeydo bin/test.prg fr955
  ```

### Troubleshooting
- If `monkeyc -d <device>` reports `Invalid device id`, check which simulator devices are installed locally (PowerShell):
  ```powershell
  dir "$env:APPDATA\Garmin\ConnectIQ\Devices"
  ```
- If `monkeyc` reports it cannot load the private key, the `-y <developer_key_path>` is missing/invalid. Do not commit signing keys.

## 3. Code Style & Conventions

Adhere strictly to the existing Monkey C style.

### Naming Conventions
- **Classes**: PascalCase (e.g., `CaffeineModel`, `MainMenuDelegate`).
- **Functions**: camelCase (e.g., `loadLogs`, `calculateRemaining`).
- **Variables**: camelCase (e.g., `halfLife`, `totalMg`).
- **Private Member Variables**: **Must** start with an underscore `_`.
  - Example: `private var _logs;`
  - Example: `private var _settings;`
- **Constants**: UPPER_SNAKE_CASE (e.g., `STORAGE_LOGS_KEY`).
- **File Names**: PascalCase, matching the class name (e.g., `CaffeineModel.mc`).

### Formatting
- **Indentation**: 4 spaces.
- **Braces**: K&R style (opening brace on same line).
  ```monkeyc
  function example() {
      if (condition) {
          // code
      }
  }
  ```

### Typing & Variables
- Monkey C is dynamically typed ("duck typed").
- Use `var` for all local variable declarations.
- Explicitly check types when reading from Storage or external sources.
  ```monkeyc
  if (stored != null && stored instanceof Lang.Array) { ... }
  ```

### Documentation
- Use `//!` for documentation comments (Doxygen style) above functions and classes.
- Document parameters (`@param`) and return values (`@return`).
  ```monkeyc
  //! Calculate remaining caffeine
  //! @param dosage Initial dose in mg
  //! @return Remaining caffeine in mg
  function calculateRemaining(dosage) { ... }
  ```

## 4. Architecture & Patterns

### MVC Pattern
The app follows a Model-View-Delegate pattern common in Connect IQ:
- **Model** (`CaffeineModel.mc`): Handles logic, data storage, and calculations.
- **View** (`*View.mc`): Handles drawing to the screen (`onUpdate`).
- **Delegate** (`*Delegate.mc`): Handles user input (`onSelect`, `onMenu`).

### Storage
- Use `Toybox.Application.Storage` for persistent data.
- **Always** handle `null` values returned from Storage (first run).
- **Always** validate the type of data retrieved from Storage.

### Resources
- Strings, Drawables, and Layouts are in `resources/`.
- Access them via `Rez` module (e.g., `Rez.Strings.AppName`).
- Do not hardcode strings in `.mc` files; add them to `resources/strings/strings.xml`.

### Configuration
- App tunables (threshold defaults, drink presets, picker ranges, UI colors, etc.) live in `source/Config.mc`.
- Prefer referencing `Config.*` over duplicating constants in multiple files.
- If a value should be easy to tweak later, put it in `source/Config.mc`.

### Error Handling
- Use `if (obj != null)` checks extensively.
- Monkey C supports `try/catch` (`using Toybox.Lang;`), but explicit null checking is preferred for control flow.

## 5. Testing Guidelines

- There are currently no tests.
- When adding tests, use the `(:test)` annotation on functions.
- Test functions take a `logger` parameter.
  ```monkeyc
  (:test)
  function testCalculation(logger) {
      var model = new CaffeineModel();
      // ... assert ...
      return true;
  }
  ```

## 6. General Agent Rules

1. **Read Before Write**: Always read the file you are modifying first to understand context and imports.
2. **Imports**: Check the top of the file. If you use a new module (e.g., `Toybox.Math`), ensure `using Toybox.Math;` is present.
3. **No External Deps**: You cannot import third-party libraries. You must implement utility logic within the codebase.
4. **Output**: When asked to debug, use `System.println("DEBUG: " + val);`.
5. **Safety**: Never commit secrets or local machine artifacts.
   - Signing keys: `dev-key.der`, `dev-key.pem`, `*.der`, `*.pem`
   - Crash logs: `hs_err_pid*.log`
   - Local screenshots/artifacts (unless explicitly requested for docs): `data/*.png`
