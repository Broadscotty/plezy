import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/screens/music/speed_sheet.dart';
import 'package:plezy/services/music/music_playback_service.dart';
import 'package:provider/provider.dart';

class _FakeMusicService extends StubMusicPlaybackService {
  double speed = 1.0;
  double pitch = 1.0;
  final List<double> appliedPitches = [];

  @override
  double get playbackSpeed => speed;

  @override
  Future<void> setPlaybackSpeed(double value) async {
    speed = value;
    notifyListeners();
  }

  @override
  double get playbackPitch => pitch;

  @override
  Future<void> setPlaybackPitch(double value) async {
    pitch = value;
    appliedPitches.add(value);
    notifyListeners();
  }
}

void main() {
  setUpAll(() async {
    await LocaleSettings.setLocale(AppLocale.en);
  });

  Future<_FakeMusicService> pumpSheet(WidgetTester tester, {Size size = const Size(390, 844)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final service = _FakeMusicService();
    await tester.pumpWidget(
      ChangeNotifierProvider<MusicPlaybackService>.value(
        value: service,
        child: const MaterialApp(home: Scaffold(body: SpeedSheet())),
      ),
    );
    await tester.pumpAndSettle();
    return service;
  }

  testWidgets('pitch presets apply without closing the sheet', (tester) async {
    final service = await pumpSheet(tester);

    expect(find.text('Pitch'), findsOneWidget);
    expect(SpeedSheet.pitchPresets, [0.75, 0.8, 0.85, 0.9, 0.95, 1.0, 1.05, 1.1, 1.15, 1.2, 1.25]);

    await tester.tap(find.text('0.9x'));
    await tester.pumpAndSettle();

    expect(service.appliedPitches, [0.9]);
    expect(service.playbackPitch, 0.9);
    // Sheet stays open so the pitch can be auditioned/adjusted.
    expect(find.text('Pitch'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders without overflow at Fold-open width', (tester) async {
    await pumpSheet(tester, size: const Size(850, 1000));

    expect(find.text('Pitch'), findsOneWidget);
    expect(find.text('1.25x'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
