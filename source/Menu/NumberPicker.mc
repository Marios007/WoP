//! Picker that allows the user to choose a week number for a numeric property
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.Properties;


class NumberPicker extends WatchUi.Picker {

    //! Constructor
    //! @param key property that is edited, its current value is preselected
    //! @param start first selectable number
    //! @param stop last selectable number
    //! @param titleId string resource shown as title
    public function initialize(key as String, start as Number, stop as Number, titleId) {
        var title = new WatchUi.Text({:text=>titleId, :locX=>WatchUi.LAYOUT_HALIGN_CENTER,
            :locY=>WatchUi.LAYOUT_VALIGN_BOTTOM,:font=>Graphics.FONT_SYSTEM_TINY, :color=>Graphics.COLOR_WHITE});
        var current = Properties.getValue(key);
        var index = 0;
        if (current instanceof Number && current >= start && current <= stop) {
            index = current - start;
        }

        Picker.initialize({:title=>title, :pattern=>[new $.NumberFactory(start, stop, 1, {:font=>Graphics.FONT_NUMBER_MEDIUM})],
            :defaults=>[index]});
    }

    //! Update the view
    //! @param dc Device Context
    public function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        Picker.onUpdate(dc);
    }

}
