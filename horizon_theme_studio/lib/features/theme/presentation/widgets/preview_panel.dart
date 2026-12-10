import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/studio_document_notifier.dart';
import 'phone_preview.dart';

/// Live preview with Home/Drawer switch and wallpaper paging.
class PreviewPanel extends ConsumerStatefulWidget {
  const PreviewPanel({super.key});

  @override
  ConsumerState<PreviewPanel> createState() => _PreviewPanelState();
}

class _PreviewPanelState extends ConsumerState<PreviewPanel> {
  PreviewScreen _screen = PreviewScreen.home;
  int _wallpaper = 0;

  @override
  Widget build(BuildContext context) {
    final count = ref.watch(studioDocumentProvider.select((d) => d.project.wallpapers.length));
    final index = count == 0 ? 0 : _wallpaper.clamp(0, count - 1);
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(Gap.l),
      child: Column(
        children: [
          Row(
            children: [
              Text('Live preview', style: text.titleSmall),
              const Spacer(),
              SegmentedButton<PreviewScreen>(
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
                segments: const [
                  ButtonSegment(value: PreviewScreen.home, label: Text('Home')),
                  ButtonSegment(value: PreviewScreen.drawer, label: Text('Drawer')),
                ],
                selected: {_screen},
                onSelectionChanged: (s) => setState(() => _screen = s.first),
              ),
            ],
          ),
          const SizedBox(height: Gap.m),
          Expanded(
            child: Center(child: PhonePreview(screen: _screen, wallpaperIndex: index)),
          ),
          if (count > 1) ...[
            const SizedBox(height: Gap.s),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Previous wallpaper',
                  onPressed: index > 0 ? () => setState(() => _wallpaper = index - 1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('Wallpaper ${index + 1} of $count', style: text.bodySmall),
                IconButton(
                  tooltip: 'Next wallpaper',
                  onPressed: index < count - 1 ? () => setState(() => _wallpaper = index + 1) : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
