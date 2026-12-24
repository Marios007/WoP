//! Trimester colors for the arc, the trimester text and the glance bar:
//! soft rose -> violet -> sky blue instead of the traffic-light red/yellow/green.
//! All three are exact colors of the 64-color palette of MIP displays
//! (channels 00/55/AA/FF), so they look the same on MIP and AMOLED watches,
//! and all have a contrast ratio above 5:1 on black.

(:glance)
const TRI1_COLOR = 0xFF55AA; // rose

(:glance)
const TRI2_COLOR = 0xAA55FF; // violet

(:glance)
const TRI3_COLOR = 0x55AAFF; // sky blue

//! baby mode (after the birth): ring, glance bar and highlights
(:glance)
const BABY_COLOR = 0xFFAA55; // apricot

//! the same colors darkened, for the time that is still to come:
//! [1st, 2nd, 3rd trimester, baby] for AMOLED and for the 64 colors of the MIP displays
(:glance)
function dimColors() as Toybox.Lang.Array<Toybox.Lang.Number> {
    var settings = Toybox.System.getDeviceSettings();
    if ((settings has :requiresBurnInProtection) && settings.requiresBurnInProtection) {
        return [0x5C2440, 0x41265E, 0x234567, 0x5C3E22] as Toybox.Lang.Array<Toybox.Lang.Number>;
    }
    return [0xAA0055, 0x5500AA, 0x0055AA, 0xAA5500] as Toybox.Lang.Array<Toybox.Lang.Number>;
}

(:glance)
function trimesterColor(trimester as Toybox.Lang.Number) as Toybox.Lang.Number {
    if (trimester == 1) {
        return TRI1_COLOR;
    }
    return (trimester == 2) ? TRI2_COLOR : TRI3_COLOR;
}
