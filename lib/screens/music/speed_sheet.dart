import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../focus/focusable_button.dart';
import '../../widgets/focusable_list_tile.dart';
import '../../i18n/strings.g.dart';
import '../../services/music/music_playback_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/bottom_sheet_header.dart';
import '../../widgets/overlay_sheet.dart';

/// Open the playback-speed sheet for the music player (audiobooks).
/// The caller's screen must have an [OverlaySheetHost] ancestor (all
/// now-playing layouts do).
Future<void> showSpeedSheet(BuildContext context) {
  return OverlaySheetController.of(context).show<void>(showDragHandle: true, builder: (_) => const SpeedSheet());
}

/// Speed + pitch picker for the music player. Speed mirrors the video
/// player's preset list (0.25x–8x); pitch is audiobook-only (0.75x–1.25x in
/// 0.05 steps, independent of speed). Both persist as defaults so an
/// audiobook user's pace and narrator pitch survive track changes and
/// restarts. Choosing a speed closes the sheet (as before); choosing a
/// pitch keeps it open so the change can be auditioned and adjusted.
class SpeedSheet extends StatelessWidget {
  const SpeedSheet({super.key});

  static const List<double> presets = [
    0.25,
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    1.75,
    2.0,
    2.25,
    2.5,
    2.75,
    3.0,
    3.5,
    4.0,
    5.0,
    6.0,
    8.0,
  ];

  static const List<double> pitchPresets = [0.75, 0.8, 0.85, 0.9, 0.95, 1.0, 1.05, 1.1, 1.15, 1.2, 1.25];

  @override
  Widget build(BuildContext context) {
    final service = context.watch<MusicPlaybackService>();
    final colorScheme = Theme.of(context).colorScheme;
    final currentRate = service.playbackSpeed;
    final currentPitch = service.playbackPitch;

    return Column(
      mainAxisSize: .min,
      children: [
        BottomSheetHeader(
          title: t.videoSettings.playbackSpeed,
          action: Text(
            formatPlaybackRate(currentRate, normalAtOne: true),
            style: TextStyle(fontSize: 13, color: colorScheme.primary),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 300),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: presets.length,
            itemBuilder: (context, index) {
              final speed = presets[index];
              final isSelected = (currentRate - speed).abs() < 0.01;
              final label = formatPlaybackRate(speed, normalAtOne: true);
              return FocusableListTile(
                title: Text(label, style: TextStyle(color: isSelected ? colorScheme.primary : null)),
                trailing: isSelected ? AppIcon(Symbols.check_rounded, fill: 1, color: colorScheme.primary) : null,
                onTap: () async {
                  await service.setPlaybackSpeed(speed);
                  if (context.mounted) OverlaySheetController.of(context).close();
                },
              );
            },
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(child: Text(t.music.pitch, style: Theme.of(context).textTheme.titleSmall)),
              Text(
                formatPlaybackRate(currentPitch, normalAtOne: true),
                style: TextStyle(fontSize: 13, color: colorScheme.primary),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final pitch in pitchPresets)
                  FocusableButton(
                    onPressed: () => service.setPlaybackPitch(pitch),
                    child: ChoiceChip(
                      label: Text(formatPlaybackRate(pitch, normalAtOne: true)),
                      selected: (currentPitch - pitch).abs() < 0.01,
                      onSelected: (_) => service.setPlaybackPitch(pitch),
                      labelStyle: TextStyle(
                        color: (currentPitch - pitch).abs() < 0.01 ? colorScheme.onPrimary : colorScheme.onSurface,
                      ),
                      selectedColor: colorScheme.primary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
