/** @param {Runner} app */
function main(app) {
    app.waitForText("bike-picsum.jpg");
    app.expectText("4912x3264 px");
    app.marker("Image HalfBlock (Auto)");
    app.sleep(850);

    app.press("m");
    app.expectText("HalfBlock: 2 px/cell");
    app.press("m");
    app.expectText("Braille: 8 dots/cell");
    app.marker("Braille RenderMode");
    app.sleep(800);

    app.press("m");
    app.expectText("ASCII: ASCII ramp");
    app.marker("ASCII RenderMode");
    app.sleep(800);

    app.press("m");
    app.expectText("Auto: kitty/sixel");
    app.press("i");
    app.expectText("panda.png");
    app.marker("PNG Image (PreserveAspectFit)");
    app.sleep(850);

    app.press("2");
    app.expectText("Clip: loading (4 frames)");
    app.marker("AnimatedSprite Sheet");
    app.sleep(900);

    app.press("r");
    app.expectText("(reverse)");
    app.sleep(800);

    app.stopRecording();
}
