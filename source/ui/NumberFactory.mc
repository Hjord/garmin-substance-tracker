using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.Lang;

//! Factory for numeric picker
class NumberFactory extends WatchUi.PickerFactory {
    hidden var _start;
    hidden var _stop;
    hidden var _increment;
    hidden var _format;

    function initialize(start, stop, increment, options) {
        PickerFactory.initialize();
        _start = start;
        _stop = stop;
        // Guard against division by zero
        if (increment == 0) {
            increment = 1;
        }
        _increment = increment;

        if (options != null && options.hasKey(:format)) {
            _format = options[:format];
        } else {
            _format = "%d";
        }
    }

    function getIndex(value) {
        return (value - _start) / _increment;
    }

    function getSize() {
        return (_stop - _start) / _increment + 1;
    }

    function getValue(index) {
        return _start + (index * _increment);
    }

    function getDrawable(index, selected) {
        var val = getValue(index);
        // Ensure val is a Number for format()
        if (val instanceof Toybox.Lang.Number || val instanceof Toybox.Lang.Float || val instanceof Toybox.Lang.Long || val instanceof Toybox.Lang.Double) {
             return new WatchUi.Text({
                :text=>val.format(_format),
                :color=>Graphics.COLOR_WHITE,
                :font=>Graphics.FONT_NUMBER_MEDIUM,
                :locX=>WatchUi.LAYOUT_HALIGN_CENTER,
                :locY=>WatchUi.LAYOUT_VALIGN_CENTER
            });
        }
        return new WatchUi.Text({:text=>""});
    }
}
