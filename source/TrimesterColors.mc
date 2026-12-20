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
