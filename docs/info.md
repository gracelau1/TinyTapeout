<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

A red Game of Thrones House Targaryen logo bounces around a 640x480 @ 60 Hz VGA display, like the classic DVD screensaver.

- A VGA sync generator produces HSync, VSync and the pixel coordinates.
- A 128x128 one-bit bitmap ROM stores the logo. It is scaled to about 154x307 pixels on screen.
- Once per frame, the logo moves one pixel horizontally and one vertically, and reverses direction when it hits a screen edge.
- Pixels that are part of the logo are drawn in red, and everything else is black.

## How to test

1. Connect a Tiny VGA PMOD to the output pins and plug it into a VGA monitor.
2. Run the design at 25.175 MHz and reset it.
3. You should see a single red Targaryen logo bouncing around on a black background.
4. Optional: set `ui[0]` high to tile the logo across the whole screen. Leave it low for normal operation.

## External hardware

- Tiny VGA PMOD (2-bit per channel RGB, HSync, VSync) on the output pins
- VGA monitor
