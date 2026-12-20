import Toybox.Lang;
import Toybox.WatchUi;

//! number of pages: pregnancy 0 = week/trimester, 1 = size/weight, 2 = size comparison;
//! baby mode 0 = age, 1 = birth
function pageCount() as Number {
    return $.isBorn() ? 2 : 3;
}

//! the main pages: a ViewLoop with page indicator where available (API 3.4+),
//! otherwise the pages are pushed onto the view stack one after another
function getMainViews(calc, drawer) as Array {
    if (WatchUi has :ViewLoop) {
        var factory = new WoPPageFactory(calc, drawer);
        var loop = new WatchUi.ViewLoop(factory, {:page => 0, :wrap => true});
        factory.setLoop(loop);
        return [loop, new WatchUi.ViewLoopDelegate(loop)];
    }
    return $.createPage(0, calc, drawer, null);
}

//! replace the current pages by freshly built main pages (after switching between
//! pregnancy and baby mode)
//! @param pops number of views on top of the main pages to close first
function restartMainViews(calc, drawer, pops as Number) as Void {
    for (var i = 0; i < pops; i++) {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
    var views = $.getMainViews(calc, drawer);
    WatchUi.switchToView(views[0] as View, views[1] as BehaviorDelegate, WatchUi.SLIDE_IMMEDIATE);
}

//! create the view and its delegate for the given page
//! @param loop weak reference to the ViewLoop, null if pages are pushed
//! @return [View, WoPPageDelegate]
function createPage(page as Number, calc, drawer, loop as WeakReference?) as Array {
    var view;
    if ($.isBorn()) {
        view = (page == 0) ? new BabyView(calc, drawer) : new BirthView(calc, drawer);
    } else if (page == 0) {
        view = new WoPView(calc, drawer);
    } else if (page == 1) {
        view = new WoPView2(calc, drawer);
    } else {
        view = new WoPView3(calc, drawer);
    }
    return [view, new WoPPageDelegate(page, calc, drawer, loop)];
}

//! provides the pages to the ViewLoop (only used on devices with API 3.4+)
class WoPPageFactory extends WatchUi.ViewLoopFactory {

    private var _calc;
    private var _drawer;
    private var _loop as WeakReference? = null; // weak: the loop already holds the factory

    function initialize(calc, drawer) {
        ViewLoopFactory.initialize();
        _calc = calc;
        _drawer = drawer;
    }

    function setLoop(loop as ViewLoop) as Void {
        _loop = loop.weak();
    }

    function getSize() as Number {
        return $.pageCount();
    }

    function getView(page as Number) {
        return $.createPage(page, _calc, _drawer, _loop);
    }
}

//! Input handling shared by all pages.
//! In a ViewLoop the loop itself turns the pages (swipe / UP / DOWN); START turns
//! to the next page. Without ViewLoop the pages are pushed and popped here.
//! MENU opens the settings on every page.
class WoPPageDelegate extends WatchUi.BehaviorDelegate {

    private var _page as Number;
    private var _calc;
    private var _drawer;
    private var _loop as WeakReference?;

    function initialize(page as Number, calc, drawer, loop as WeakReference?) {
        BehaviorDelegate.initialize();
        _page = page;
        _calc = calc;
        _drawer = drawer;
        _loop = loop;
    }

    function onNextPage() as Boolean {
        if (_loop != null) {
            return false; // the ViewLoop turns the page
        }
        showNextPage();
        return true; // also swallow it on the last page
    }

    function onSelect() as Boolean {
        if (_loop != null) {
            var loop = _loop.get();
            if (loop != null) {
                (loop as ViewLoop).changeView(WatchUi.ViewLoop.DIRECTION_NEXT);
                return true;
            }
            return false;
        }
        return showNextPage();
    }

    function onPreviousPage() as Boolean {
        return closePage();
    }

    function onBack() as Boolean {
        return closePage();
    }

    function onMenu() as Boolean {
        // without ViewLoop the pages below this one have to be closed when the mode changes
        var pagesBelow = (_loop != null) ? 0 : _page;
        WatchUi.pushView(new MenuSettingsView(), new $.Menu2Delegate(_calc, _drawer, pagesBelow), WatchUi.SLIDE_LEFT);
        return true;
    }

    //! push the next page, if there is one
    private function showNextPage() as Boolean {
        if (_page >= $.pageCount() - 1) {
            return false;
        }
        var next = $.createPage(_page + 1, _calc, _drawer, null);
        WatchUi.pushView(next[0] as View, next[1] as BehaviorDelegate, WatchUi.SLIDE_UP);
        return true;
    }

    //! go back to the previous page; on the first page (and in a ViewLoop)
    //! let the system handle it (exit / ViewLoop navigation)
    private function closePage() as Boolean {
        if (_loop != null || _page == 0) {
            return false;
        }
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
