import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../focus/focusable_button.dart';
import '../../widgets/focusable_list_tile.dart';
import '../../i18n/strings.g.dart';
import '../../services/music/music_playback_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/overlay_sheet.dart';

/// Open the playback-speed sheet for the music player (audiobooks).
/// The caller's screen must have an [OverlaySheetHost] ancestor (all
/// now-playing layouts do).
Future<void> showSpeedSheet(BuildContext context) {
  return OverlaySheetController.of(context).show<void>(showDragHandle: true, builder: (_) => const SpeedSheet());
}

/// Speed + pitch picker for the music player. Speed mirrors the video
/// player's preset list (0.25x–8x); pitch is audiobook-only (just 0.95x /
/// normal / 1.05x, a subtle narrator-voice preference independent of
/// speed). Both persist as defaults so an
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

  static const List<double> pitchPresets = [0.95, 1.0, 1.05];

  @override
  Widget build(BuildContext context) {
    final service = context.watch<MusicPlaybackService>();
    final colorScheme = Theme.of(context).colorScheme;
    final currentRate = service.playbackSpeed;
    final currentPitch = service.playbackPitch;

    return Column(
      mainAxisSize: .min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
          ),
          child: Row(
            children: [
              const SizedBox(width: 48),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: t.videoSettings.playbackSpeed,
                    children: [
                      TextSpan(
                        text: '  ${formatPlaybackRate(currentRate, normalAtOne: true)}',
                        style: TextStyle(fontSize: 13, color: colorScheme.primary),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ExcludeFocusTraversal(
                child: IconButton(
                  icon: const AppIcon(Symbols.close_rounded, fill: 1),
                  onPressed: () => OverlaySheetController.closeAdaptive(context),
                ),
              ),
            ],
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
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                title: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: isSelected ? colorScheme.primary : null),
                    ),
                    if (isSelected)
                      Positioned(
                        right: 0,
                        child: AppIcon(Symbols.check_rounded, fill: 1, color: colorScheme.primary),
                      ),
                  ],
                ),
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
          child: Text.rich(
            TextSpan(
              text: t.music.pitch,
              children: [
                TextSpan(
                  text: '  ${formatPlaybackRate(currentPitch, normalAtOne: true)}',
                  style: TextStyle(fontSize: 13, color: colorScheme.primary),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Align(
            alignment: Alignment.center,
            child: Wrap(
              alignment: WrapAlignment.center,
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
