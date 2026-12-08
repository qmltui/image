/** @param {Runner} app */
function main(app) {
    app.waitForText("QmlTui.Image");
    app.expectText("bike-picsum.jpg");
    app.expectText("Auto");
    app.expectText("4912x3264 px");

    // Static Image tab must remain idle with zero repaints.
    const framesBeforeIdle = app.frameCount();
    app.advanceTime(300);
    if (app.frameCount() !== framesBeforeIdle) {
        app.fail("Expected zero idle repaints on static Image tab");
    }

    // Cycle renderMode: Auto -> HalfBlock -> Braille -> ASCII.
    app.press("m");
    app.expectText("HalfBlock: 2 px/cell");
    app.press("m");
    app.expectText("Braille: 8 dots/cell");
    app.press("m");
    app.expectText("ASCII: ASCII ramp");
    app.press("m");
    app.expectText("Auto: kitty/sixel");

    // Switch sample image to PNG and cycle fillMode.
    app.press("i");
    app.expectText("panda.png");
    app.press("f");
    app.expectText("PreserveAspectCrop");
    app.press("f");
    app.expectText("Stretch");

    // Switch to AnimatedSprite tab and verify deterministic ClockTimer stepping.
    app.press("2");
    app.expectText("Clip: loading (4 frames)");
    app.expectText("Frame 64x64 px of 256x64 sprite sheet");
    app.expectText("frame 1/4");
    app.advanceTime(200);
    app.expectText("frame 2/4");

    // Pause, switch clip, and toggle reverse.
    app.press("Space");
    app.expectText("(paused)");
    const pausedFrame = app.frameText();
    app.advanceTime(400);
    if (app.frameText() !== pausedFrame) {
        app.fail("Paused AnimatedSprite must not advance");
    }

    app.press("Right");
    app.expectText("Clip: loading tail (2 frames)");
    app.press("r");
    app.expectText("(reverse)");

    app.press("q");
}
