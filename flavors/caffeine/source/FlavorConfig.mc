using Toybox.Lang;

//! Flavor-specific configuration module
//! Each substance (caffeine, alcohol, etc.) can have its own settings file
//! Load flavors via: require "flavors/alcohol/source"
//! Key: FLAVOR_CONFIG (dictionary) - maps flavor name to [ID, Name, Unit, DecayType, DefaultHalfLife, EliminationRate, DefaultMax, Drinks]

module FlavorConfig {
    private var _currentFlavor = "caffeine";
    private var _cache;

    function initialize() {
        _currentFlavor = "caffeine";
        _cache = {};
    }

    function loadFlavor(flavorName) {
        if (_cache.hasKey(flavorName)) {
            return _cache[flavorName];
        }

        var configPath = getFlavorConfigPath(flavorName);
        var config = loadConfig(configPath);

        if (config != null) {
            _cache[flavorName] = config;
            return config;
        }

        return null;
    }

    function getCurrentFlavor() {
        return _currentFlavor;
    }

    function setCurrentFlavor(flavorName) {
        _currentFlavor = flavorName;
    }

    function getFlavorConfig(flavorName) {
        var config = loadFlavor(flavorName);
        if (config == null) {
            return null;
        }
        return config;
    }

    function getConfig() {
        return getFlavorConfig(_currentFlavor);
    }

    private function getFlavorConfigPath(flavorName) {
        return "flavors/" + flavorName + "/source/" + flavorName + "Config.mc";
    }

    private function loadConfig(configPath) {
        var exists = System.isFile(configPath);
        if (!exists) {
            System.println("DEBUG: Flavor config not found: " + configPath);
            return null;
        }

        var content = System.readFile(configPath);
        var module = eval(content);
        return module;
    }
}
