# Gapai

A floating touchpad for an Android phone whose screen is **only partly touchable**, and for a large phone or tablet a thumb cannot cover.

The finger stays on the glass that still works. The cursor moves, and a tap on the pad becomes a click at the cursor, including buttons that sit in a dead zone.

This is not a normal one-handed mode. The pad can sit on the **bottom, top, left, or right**, and you can drag it if the broken area swallows it.

Gapai is an MIT-licensed alternative to the closed-source pads on the Play Store, first among them [Touchpad for Big Phone & Tab](https://play.google.com/store/apps/details?id=com.mpointer.touchpad.bigphones). Same idea: a small pad, a mouse cursor, a tap that clicks where the cursor is, without shrinking the screen.

## What it looks like in use

These frames are the interactive preview. On a phone the same overlay is drawn on top of other apps.

### 1. Park the pad on the living edge

The hatched band is the dead zone. On a tall phone the top is often out of thumb reach, or the digitizer there is gone. The pad stays at the bottom.

![Pad parked on the bottom edge, dead zone across the top](docs/01-bottom-pad.png)

### 2. Drag, do not stretch

A short drag on the pad moves the cursor across the whole screen, including into the dead band. The finger never has to leave the pad.

![Cursor moved into the dead zone, toward the Pay now button](docs/02-cursor-on-bill.png)

### 3. Tap the pad to click

A tap on the pad is a click at the cursor. The bill button sits in the dead zone and still opens.

![Bill screen opened by a click that landed in the dead zone](docs/03-bill-opened.png)

### 4. Move the pad if that edge dies too

Top, bottom, left, or right. If the pad itself lands on broken glass, drag its header or pick another edge.

![Touchpad parked on the right, dead zone on the left](docs/04-side-pad.png)

### Clip

[using-the-pad.webm](docs/using-the-pad.webm) — drag on the pad, then tap. The click lands in the dead zone and the bill opens. No audio.

## Play Store apps this stands next to

These are released apps, not source you can build. Gapai is the open version of the same job. It does not copy their icons, listings, or paid extras.

| App | What it is | How Gapai differs |
| --- | --- | --- |
| [Touchpad for Big Phone & Tab](https://play.google.com/store/apps/details?id=com.mpointer.touchpad.bigphones) | A pad on part of the screen and a mouse cursor. Drag to move, tap to click, action buttons, minimize. Meant for a big phone or tablet, one hand, without shrinking the UI. Accessibility service. | Closest match. Gapai is MIT, no store account, and the pad can sit on any edge so it stays off broken glass. |
| [SimpleTouchPad](https://play.google.com/store/apps/details?id=com.x0.strai.simplepad) (StrAI) | Floating pad for a large screen. Resize, hide, pinch with one finger, light record-and-replay. Extra cursors, per-app layouts, and a flick menu are in-app purchases. | No pinch-with-one-finger, no macro replay, no paid skins. |
| [Mobile Cursor Mouse Touchpad](https://play.google.com/store/apps/details?id=naveen.mobilecursor.mousetouchpad) | Cursor from a small pad for a big phone, a tablet, or a cracked digitizer. Pad size, opacity, and corner are adjustable. | Same job. Gapai keeps settings in the app you already have open, and the source is public. |
| [Mouse Touchpad for Big Phone](https://play.google.com/store/apps/details?id=big.phone.mouse.ultimate.mouse.pointer) | Cursor pad for a tall screen or a damaged area. Tap, long-press, swipe, and drag at the cursor. | Same gestures. Gapai does not add a color-picker or other store extras. |
| [Mouse & Screen Cursor Touchpad](https://play.google.com/store/apps/details?id=com.screenmobile.cursor) | One-hand cursor that can highlight buttons. Its accessibility service watches the screen to do that. | Gapai does not read the screen. It only injects the gesture you asked for. |
| [Easy Touch](https://play.google.com/store/apps/details?id=ios.easytouch.assistivetouch) | One floating button for Back, Home, Recents, screenshot, and lock. Not a cursor. | Use it if you only need system buttons. It cannot click an arbitrary spot in a dead zone. |
| [FRep2](https://play.google.com/store/apps/details?id=com.x0.strai.secondfrep) (StrAI) | Record a sequence of taps and replay it. SimpleTouchPad points here for heavier macros. | Not covered. Gapai does not record macros. |
| One-handed mode (system) | Shrinks the whole interface so a thumb can reach the former top. The glass under the shrunk window still has to work. | Gapai does not shrink the UI, and it can click glass that no longer responds. |

## Other open-source tools

Different jobs, useful when a floating pad is not what you need.

| Project | Instead of | Notes |
| --- | --- | --- |
| [One Patch](https://github.com/Overbaker/One-Patch) | Ghost-touch blockers on the Play Store | A rectangle that swallows accidental taps on cracked glass. It does not drive a cursor. |
| [dot](https://github.com/atomiCat/dot) | One-hand click helpers | A floating dot that taps through `adb` input. Needs a computer once. The click is slower. |
| [ADB Touchpad](https://github.com/AlexanderZhk/adb-touchpad) | Full-screen mouse mode | The whole phone becomes a relative mouse via on-device wireless debugging. Experimental. |
| [DeskControl](https://github.com/exiarepairii/deskcontrol) | Phone as a pad for a monitor | The phone drives one app on a wired external display. Android 11+. |
| [Extend](https://github.com/jqssun/android-display-extend) | DeX-style desktops | Apps on an external display, with an on-screen touchpad and keyboard. |
| [Remote Touchpad](https://github.com/Unrud/remote-touchpad) | Paid “phone as a laptop trackpad” apps | GPL-3.0. The phone’s browser is a trackpad for a computer on the same network. |
| [scrcpy](https://github.com/Genymobile/scrcpy) | PC remote-control suites | Apache-2.0. The other direction: a computer drives the phone when the whole digitizer is dead. |

## How to use it

1. Install a release APK (see below).
2. Open Gapai.
3. Allow **display over other apps**.
4. On Android 13 and newer, open Gapai’s app info, tap the three-dot menu, and choose **Allow restricted settings**. This is required for an APK installed outside the Play Store.
5. Open Accessibility, turn on the **Gapai** service, and accept the prompt.
6. Allow notifications, then tap **Start touchpad**.
7. Park the pad on the edge that still responds.

On HyperOS or MIUI, also allow Autostart, set the battery to unrestricted, and allow pop-up windows while the app runs in the background. Otherwise the pad dies when the screen locks.

Move one finger on the pad to slide the cursor. A short tap clicks. Two fingers scroll. **Hold** is a long-press. **Drag** picks an object up and follows the finger. **Back**, **Home**, and **Recents** are system navigation.

If the pad itself falls into the dead zone, drag the **Gapai** title in the pad header, or open the Gapai notification and choose **Bottom** or **Top**. Left and right are on the Settings page.

## Saved motions

The pad can store a collection of shortcuts and play any of them again, as many times as you want. Up to 24.

- **Titik** / **Save click** saves an instant click at the cursor. One tap on that button clicks the same spot later, including a button in a dead zone.
- **Rekam** / **Record** records the pointer from where it is to where you let go. Playing it moves along that path, then clicks the end.
- **Besar** / **Large** makes the next saved button large.

The same collection is on the **Gerak** tab, where you can rename, resize, delete, or play a motion. It is stored with the other settings, so it survives closing the app. The touchpad has to be running before Play can send the gesture.

Three motions after one instant click, one recorded path, and one large click. The phone pad shows the same buttons.

![Preview with a saved click, a recorded path, and a large replay button](docs/08-preview-with-motions.png)

The collection itself. Tap a name to play that motion again. Delete removes it.

![Motion collection with Click 1, Path 1, and a large Click 2](docs/06-motion-collection.png)

On the touchpad, the saved motions sit under the gesture buttons. The large one is the tall accent button.

![Saved motions as buttons on the touchpad](docs/07-motions-on-pad.png)



## Getting an APK

Every push to `main` runs [GitHub Actions](https://github.com/myusp/gapai/actions). Download the **gapai-release** artifact. That APK is signed with the debug key so it can be installed immediately; do not ship it to the Play Store.

You can also build it:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Needs Flutter stable (this project was created with Flutter 3.50 / Dart 3.14) and the Android SDK. The app targets Android 8 and newer.

## Architecture

Follows the Flutter architecture guide (UI / data, MVVM, unidirectional data flow):

- **View** only draws state and forwards taps.
- **ViewModel** (`ChangeNotifier`) holds screen state and commands.
- **Repository** is the only source of settings and service status.
- **Service** `MethodChannel` (`app.gapai.touchpad/bridge`) wraps Android and stores no state.

The touchpad, cursor, and gestures are **not** Flutter widgets. The accessibility service and overlay window have to live above other apps, so that part is Kotlin and is commanded from Flutter. Settings live in the same `SharedPreferences`, so the overlay keeps running after the Flutter UI closes.

Navigation uses `go_router`. Wide screens use a `NavigationRail`. Narrow screens use a `NavigationBar`.

## Permissions

| Permission | What it is for |
| --- | --- |
| Display over other apps | The touchpad panel and the cursor |
| Accessibility service | Click, long-press, swipe, drag, navigation, screenshot |
| Notifications | Foreground service, plus buttons that move the panel |
| Ignore battery optimizations | So the system does not kill the service |
| Start on boot | Optional, from settings |

The accessibility service is only used for the gestures you request. The app does not read the screen in order to send it anywhere.
