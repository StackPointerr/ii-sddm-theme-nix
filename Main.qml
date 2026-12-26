// Config created by Keyitdev https://github.com/Keyitdev/sddm-astronaut-theme
// Copyright (C) 2022-2025 Keyitdev
// Distributed under the GPLv3+ License https://www.gnu.org/licenses/gpl-3.0.html
// Modified by 3d3f for the "ii-sddm-theme" project (2025)

import "."
import "../"
import "Components"
import Qt5Compat.GraphicalEffects
import QtMultimedia
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import SddmComponents

Pane {
  id: root

  readonly property variant screenGeometry: screenModel.geometry(screenModel.primary)

  padding: 0
  focus: true
  anchors.fill: parent
  x: screenGeometry.x || 0
  y: screenGeometry.y || 0

  Item {
    id: sizeHelper
    anchors.fill: parent

    readonly property string rawBackground: (config.background || config.Background || "").toString()
    readonly property string bgExtension: {
      if (!rawBackground) return "";
      const parts = rawBackground.split(".");
      return parts.length > 1 ? parts.pop().toLowerCase() : "";
    }
    readonly property bool isVideo: ["avi", "mp4", "mov", "mkv", "m4v", "webm"].includes(bgExtension)
    readonly property bool isGif: bgExtension === "gif"
    property bool showFallbackColor: false

    Item {
      id: backgroundContainer
      anchors.fill: parent

      // Static image loader (used for .webp, .png, .jpg, etc.)
      Loader {
        id: staticImageLoader
        anchors.fill: parent
        active: !sizeHelper.isVideo && !sizeHelper.isGif && !sizeHelper.showFallbackColor && sizeHelper.rawBackground !== ""
        sourceComponent: Image {
          source: Settings.panelFamily === "waffle" ? Qt.resolvedUrl("Backgrounds/windows.png") : Qt.resolvedUrl(sizeHelper.rawBackground)
          anchors.fill: parent
          horizontalAlignment: Image.AlignHCenter
          verticalAlignment: Image.AlignVCenter
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
          cache: true
          mipmap: true

          onStatusChanged: {
            if (status === Image.Error) {
              console.log("Static background load failed, using fallback:", source);
              sizeHelper.showFallbackColor = true;
            }
          }
        }
      }

      // Animated image loader (only used for .gif)
      Loader {
        id: animatedImageLoader
        anchors.fill: parent
        active: !sizeHelper.isVideo && sizeHelper.isGif && !sizeHelper.showFallbackColor && sizeHelper.rawBackground !== ""
        sourceComponent: AnimatedImage {
          source: Qt.resolvedUrl(sizeHelper.rawBackground)
          anchors.fill: parent
          horizontalAlignment: Image.AlignHCenter
          verticalAlignment: Image.AlignVCenter
          fillMode: Image.PreserveAspectCrop
          speed: config.BackgroundSpeed || 1
          paused: config.PauseBackground == "true"
          asynchronous: true
          cache: true
          mipmap: true

          onStatusChanged: {
            if (status === Image.Error) {
              console.log("Animated background load failed, using fallback:", source);
              sizeHelper.showFallbackColor = true;
            }
          }
        }
      }

      // Fallback / dim color layer
      Rectangle {
        id: fallbackRect
        anchors.fill: parent
        color: config.DimBackgroundColor || "#000000"
        visible: sizeHelper.showFallbackColor ||
        (sizeHelper.isVideo && player.playbackState !== MediaPlayer.PlayingState && !config.BackgroundPlaceholder)
        z: -2
      }

      // Optional placeholder image while video loads
      Image {
        id: videoPlaceholder
        anchors.fill: parent
        source: (sizeHelper.isVideo && config.BackgroundPlaceholder) ? Qt.resolvedUrl(config.BackgroundPlaceholder) : ""
        visible: source !== "" && player.playbackState !== MediaPlayer.PlayingState
        fillMode: Image.PreserveAspectCrop
        cache: true
        asynchronous: false
        z: -1
      }

      // Video background
      MediaPlayer {
        id: player
        videoOutput: videoOutput
        source: sizeHelper.isVideo ? Qt.resolvedUrl(sizeHelper.rawBackground) : ""
        playbackRate: config.BackgroundSpeed || 1
        loops: MediaPlayer.Infinite

        Component.onCompleted: {
          if (sizeHelper.isVideo && config.PauseBackground != "true") {
            play();
          }
        }

        onErrorOccurred: (error, errorString) => {
          if (error !== MediaPlayer.NoError) {
            console.log("Video error:", errorString);
            if (!config.BackgroundPlaceholder) {
              sizeHelper.showFallbackColor = true;
            }
          }
        }
      }

      VideoOutput {
        id: videoOutput
        anchors.fill: parent
        visible: sizeHelper.isVideo && !sizeHelper.showFallbackColor
        fillMode: VideoOutput.PreserveAspectCrop
      }
    }

    Rectangle {
      id: highContrastBackground
      anchors.fill: parent
      color: "black"
      z: 0.5
      visible: Appearance.highContrastEnabled
    }

    ShaderEffectSource {
      id: bgSnapshot
      anchors.fill: backgroundContainer
      sourceItem: backgroundContainer
      live: sizeHelper.isVideo || sizeHelper.isGif   // static image = rendered once
      hideSource: false
      visible: false
    }

    MultiEffect {
      id: blur
      anchors.fill: backgroundContainer
      source: bgSnapshot
      autoPaddingEnabled: false
      blurEnabled: true
      blurMax: 48

      // 0..1 amount, replaces the old radius logic
      property real amount: {
        if (Settings.panelFamily === "waffle")
        return (loginInterfaceLoader.item?.unlocked) ? 1.0 : 0.0;
        return 1.0;
      }
      blur: amount

      visible: !Appearance.highContrastEnabled && (
        Settings.panelFamily === "waffle"
        ? amount > 0
        : (Settings.panelFamily === "ii" && Settings.lock_blur_enable)
      )
    }

    MouseArea {
      anchors.fill: parent
      onClicked: parent.forceActiveFocus()
    }

    Loader {
      id: loginInterfaceLoader
      anchors.fill: parent
      z: 2
      sourceComponent: Settings.panelFamily === "waffle"
      ? waffleLoginInterface
      : iiLoginInterface

      Component {
        id: iiLoginInterface
        IILoginInterface {
          anchors.fill: parent
        }
      }

      Component {
        id: waffleLoginInterface
        WaffleLoginInterface {
          anchors.fill: parent
        }
      }
    }

    Loader {
      id: screenCornersLoader
      anchors.fill: parent
      active: config.ScreenCorners == "true" && !Appearance.highContrastEnabled
      source: "Components/Commons/RoundCorner.qml"
      z: 10

      onLoaded: {
        item.cornerType = "inverted";
        item.cornerHeight = 25;
        item.cornerWidth = 25;
        item.corners = [0, 1, 2, 3];
        item.color = "black";
      }
    }
  }

  // Behavior on opacity {
  //     enabled: animationsEnabled
  //     NumberAnimation {
  //         duration: 150
  //         easing.type: Easing.InOutQuad
  //     }
  // }
}

