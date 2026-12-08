/** @param {Runner} app */
function main(app) {
    app.waitForText("Live Image: pictures from memory");
    app.waitForRegex("Tick [1-9]");
    app.marker("AsyncImageProvider Radar Sweep");
    // Wall time: RadarProvider renders frames asynchronously on a worker QThread.
    app.sleep(1600);

    app.press("Space");
    app.waitForText("(paused)");
    app.marker("Paused");
    app.sleep(700);

    app.press("Space");
    app.sleep(800);
    app.stopRecording();
}
