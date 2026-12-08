import 'package:material_ui/material_ui.dart';
import 'package:gapai/ui/core/widgets/page_frame.dart';

class GuideView extends StatelessWidget {
  const GuideView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guide')),
      body: PageFrame(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _Block(
              title: 'If the APK was installed by hand',
              body:
                  'Android 13 and newer block accessibility services from apps installed outside the Play Store until you allow it. Open Settings, find Gapai, open App info, tap the three-dot menu, and choose Allow restricted settings. Only then turn on the Gapai service under Accessibility. On HyperOS or MIUI, also allow Autostart, set the battery to unrestricted, and allow pop-up windows while the app is in the background.',
            ),
            _Block(
              title: 'Clicking a dead area',
              body:
                  'Park the touchpad on the edge that still responds. Slide a finger to move the cursor onto a button you cannot touch, then tap the pad once. That tap is what gets sent to the app underneath. The same gesture reaches the top of a tall screen without shrinking it into one-handed mode.',
            ),
            _Block(
              title: 'Buttons on the panel',
              body:
                  'Up, down, left, and right swipe from the cursor. Hold is a long-press. Drag picks an item up, follows the finger, then drops it on release. Back, Home, and Recents are system navigation. Notif opens the notification shade. Photo takes a screenshot. Vol changes media volume. Lock turns the screen off. Power opens the power menu.',
            ),
            _Block(
              title: 'If the panel itself gets stuck',
              body:
                  'Hold the word Gapai in the panel header and drag it onto living glass. Or open the Gapai notification and choose Bottom or Top. Left and right are on the Settings page. Shrink collapses the panel into a bubble; tap the bubble to open it again.',
            ),
            _Block(
              title: 'Saved motions',
              body:
                  'Titik stores an instant click at the cursor. Rekam follows your finger from the start point to the end point, then clicks there when you play it back. Besar makes the next saved button larger. The collection holds up to 24 motions and stays after you close the app. Rename, resize, delete, or play them from the Gerak tab. The touchpad has to be running before Play can send the gesture.',
            ),
            _Block(
              title: 'Two fingers',
              body: 'Move two fingers on the touchpad to scroll the page at the cursor, without moving the cursor.',
            ),
          ],
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(body, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45)),
        ],
      ),
    );
  }
}
