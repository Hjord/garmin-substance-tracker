using FlavorConfig;

//! Caffeine-specific configuration
module CaffeineConfig {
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

        var configPath = FlavorConfig.getFlavorConfigPath(flavorName);
        var config = FlavorConfig.loadConfig(configPath);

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

    function getConfig() {
        return loadFlavor(_currentFlavor);
    }
}
