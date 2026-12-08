pragma ComponentBehavior: Bound

import QtQml
import QmlTui
import QmlTui.Image

Terminal {
    id: root

    property int activeTab: 0
    property int sampleIndex: 0
    property int modeIndex: 0
    property int fillIndex: 0
    property int clipIndex: 0
    property bool spritePaused: false
    property bool spriteReverse: false

    readonly property list<string> tabTitles: ["1 Image", "2 AnimatedSprite"]
    readonly property list<string> sampleNames: ["bike-picsum.jpg", "panda.png"]
    readonly property list<url> sampleUrls: ["qrc:/hello_image/assets/bike-picsum.jpg", "qrc:/hello_image/assets/panda.png"]
    readonly property list<string> modeNames: ["Auto", "HalfBlock", "Braille", "ASCII"]
    readonly property list<string> modeBlurbs: ["kitty/sixel or half-block", "2 px/cell truecolor", "8 dots/cell", "ASCII ramp"]
    readonly property list<int> modeValues: [Image.Auto, Image.HalfBlock, Image.Braille, Image.ASCII]
    readonly property list<string> fillNames: ["PreserveAspectFit", "PreserveAspectCrop", "Stretch"]
    readonly property list<int> fillValues: [Image.PreserveAspectFit, Image.PreserveAspectCrop, Image.Stretch]
    readonly property list<string> clipNames: ["loading (4 frames)", "loading tail (2 frames)"]
    readonly property list<int> clipFirstCols: [0, 2]
    readonly property list<int> clipFrameCounts: [4, 2]

    title: "QmlTui.Image"
    focus: true

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Q || event.key === Qt.Key_Escape) {
            Qt.quit();
            event.accepted = true;
            return;
        }
        if (event.key === Qt.Key_1) {
            root.activeTab = 0;
            event.accepted = true;
        } else if (event.key === Qt.Key_2) {
            root.activeTab = 1;
            event.accepted = true;
        } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
            root.activeTab = (root.activeTab + 1) % 2;
            event.accepted = true;
        } else if (root.activeTab === 0 && event.key === Qt.Key_M) {
            root.modeIndex = (root.modeIndex + 1) % root.modeValues.length;
            event.accepted = true;
        } else if (root.activeTab === 0 && event.key === Qt.Key_I) {
            root.sampleIndex = (root.sampleIndex + 1) % root.sampleUrls.length;
            event.accepted = true;
        } else if (root.activeTab === 0 && event.key === Qt.Key_F) {
            root.fillIndex = (root.fillIndex + 1) % root.fillValues.length;
            event.accepted = true;
        } else if (root.activeTab === 1 && event.key === Qt.Key_Space) {
            root.spritePaused = !root.spritePaused;
            event.accepted = true;
        } else if (root.activeTab === 1 && event.key === Qt.Key_R) {
            root.spriteReverse = !root.spriteReverse;
            event.accepted = true;
        } else if (root.activeTab === 1 && (event.key === Qt.Key_Right || event.key === Qt.Key_Left)) {
            root.clipIndex = (root.clipIndex + 1) % root.clipNames.length;
            event.accepted = true;
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Header & tabs
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 2
            color: "default"

            Column {
                anchors.fill: parent

                Row {
                    width: parent.width
                    height: 1
                    spacing: 2

                    Text {
                        text: " QmlTui.Image "
                        bold: true
                        reversed: true
                    }

                    Repeater {
                        model: root.tabTitles
                        delegate: Text {
                            id: tabDelegate

                            required property string modelData
                            required property int index

                            text: " " + tabDelegate.modelData + " "
                            bold: root.activeTab === tabDelegate.index
                            reversed: root.activeTab === tabDelegate.index
                            dim: root.activeTab !== tabDelegate.index

                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.activeTab = tabDelegate.index
                            }
                        }
                    }
                }

                Text {
                    width: parent.width
                    height: 1
                    clip: true
                    text: "─".repeat(Math.max(1, parent.width))
                    dim: true
                }
            }
        }

        // Main viewport
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Tab 0: Image renderMode / fillMode / alpha compositing
            ColumnLayout {
                anchors {
                    fill: parent
                    leftMargin: 1
                    rightMargin: 1
                }
                visible: root.activeTab === 0
                spacing: 0

                Text {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    clip: true
                    text: root.sampleNames[root.sampleIndex] + "  ·  " + root.modeNames[root.modeIndex] + "  ·  " + root.fillNames[root.fillIndex]
                    color: "#7ee0ff"
                    bold: true
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: "#161b22"
                    border {
                        style: Border.Rounded
                        color: "ansi:cyan"
                    }

                    Image {
                        id: picture

                        objectName: "demoImage"
                        anchors {
                            fill: parent
                            margins: 1
                        }
                        source: root.sampleUrls[root.sampleIndex]
                        renderMode: root.modeValues[root.modeIndex]
                        fillMode: root.fillValues[root.fillIndex]
                        smooth: false
                    }
                }

                Text {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    clip: true
                    text: picture.status === Image.Ready ? (root.modeNames[root.modeIndex] + ": " + root.modeBlurbs[root.modeIndex] + "  ·  " + picture.sourceSize.width + "x" + picture.sourceSize.height + " px") : (picture.status === Image.Error ? "Image failed to load" : "Loading...")
                    color: picture.status === Image.Error ? "#f87171" : "#2cde85"
                }
            }

            // Tab 1: AnimatedSprite frame-grid sheet playback
            ColumnLayout {
                anchors {
                    fill: parent
                    leftMargin: 1
                    rightMargin: 1
                }
                visible: root.activeTab === 1
                spacing: 0

                Text {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    clip: true
                    text: "Clip: " + root.clipNames[root.clipIndex] + "  ·  frame " + (sprite.currentFrame + 1) + "/" + sprite.frameCount + (root.spritePaused ? "  (paused)" : "") + (root.spriteReverse ? "  (reverse)" : "")
                    color: "#7ee0ff"
                    bold: true
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: "#161b22"
                    border {
                        style: Border.Rounded
                        color: "ansi:magenta"
                    }

                    AnimatedSprite {
                        id: sprite

                        objectName: "demoSprite"
                        anchors {
                            fill: parent
                            margins: 1
                        }
                        source: "qrc:/hello_image/assets/loading.png"
                        fillMode: Image.PreserveAspectFit
                        smooth: false
                        frameX: root.clipFirstCols[root.clipIndex] * 64
                        frameY: 0
                        frameWidth: 64
                        frameHeight: 64
                        frameCount: root.clipFrameCounts[root.clipIndex]
                        frameDuration: 180
                        paused: root.activeTab !== 1 || root.spritePaused
                        reverse: root.spriteReverse
                    }
                }

                Text {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    clip: true
                    text: sprite.status === Image.Ready ? ("Frame " + sprite.frameWidth + "x" + sprite.frameHeight + " px of " + sprite.sourceSize.width + "x" + sprite.sourceSize.height + " sprite sheet (ClockTimer)") : "Loading..."
                    color: "#2cde85"
                }
            }
        }

        // Footer shortcut bar
        Text {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            clip: true
            dim: true
            text: root.activeTab === 0 ? " [1-2] View  [M] Mode  [I] Image  [F] Fill  [Q/Esc] Quit" : " [1-2] View [←/→] Clip [Space] Pause [R] Reverse [Q] Quit"
        }
    }
}
