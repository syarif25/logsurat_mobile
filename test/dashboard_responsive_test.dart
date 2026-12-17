import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:logsurat_mobile/data/models/dashboard_stats_model.dart';
import 'package:logsurat_mobile/data/models/user_model.dart';
import 'package:logsurat_mobile/data/services/auth_service.dart';
import 'package:logsurat_mobile/features/dashboard/dashboard_controller.dart';
import 'package:logsurat_mobile/features/dashboard/dashboard_screen.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService() {
    currentUser.value = UserModel(
      name: 'Logsurat',
      jabatan: 'Kantor Bendahara',
    );
  }
}

class _FakeDashboardController extends DashboardController {
  @override
  void onInit() {
    super.onInit();
    // Provide deterministic test data without network calls.
    stats.value = DashboardStatsModel(
      posisiSurat: const {
        'Staf Evaluasi': 15,
        'Ka. TU': 45,
        'Kabag': 104,
        'Waka Bendahara': 11,
        'Bendahara': 2,
      },
      rekapBulan: const [],
    );
  }

  @override
  Future<void> fetchStats() async {}
}

void main() {
  const screenSizes = <String, Size>{
    'iPhone SE 1st Gen (320x568)': Size(320, 568),
    'Small Android (360x640)': Size(360, 640),
    'iPhone SE 2/3 (375x667)': Size(375, 667),
    'iPhone 14 (390x844)': Size(390, 844),
    'iPhone 16 Pro Max (430x932)': Size(430, 932),
    'Tablet Portrait (768x1024)': Size(768, 1024),
  };

  setUp(() {
    Get.testMode = true;
    Get.put<AuthService>(_FakeAuthService());
    Get.put<DashboardController>(_FakeDashboardController());
  });

  tearDown(() {
    Get.reset();
  });

  for (final entry in screenSizes.entries) {
    testWidgets('All 5 posisi cards fit in 1 screen on ${entry.key}', (
      WidgetTester tester,
    ) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = entry.value;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: DashboardScreen(),
            bottomNavigationBar: const SizedBox(height: 70),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final bodyBottom = entry.value.height - 70;
      for (final label in const [
        'Staf Evaluasi',
        'Ka. TU',
        'Kabag',
        'Waka Bendahara',
        'Bendahara',
      ]) {
        final finder = find.text(label);
        expect(finder, findsOneWidget, reason: '$label missing on ${entry.key}');
        final rect = tester.getRect(finder);
        expect(
          rect.top >= 0 && rect.bottom <= bodyBottom,
          isTrue,
          reason: '$label clipped or off-screen ($rect vs bodyBottom=$bodyBottom) on ${entry.key}',
        );
      }

      // Verify zero vertical scroll offset is needed.
      final scrollable = find.byType(Scrollable);
      expect(scrollable, findsOneWidget);
      final scrollState = tester.state<ScrollableState>(scrollable);
      expect(scrollState.position.maxScrollExtent, 0.0);
    });
  }

  testWidgets('Fits without overflow with 1.3x text scale on 360x640', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.3),
        ),
        child: GetMaterialApp(
          home: Scaffold(
            body: DashboardScreen(),
            bottomNavigationBar: const SizedBox(height: 70),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final label in const [
      'Staf Evaluasi',
      'Ka. TU',
      'Kabag',
      'Waka Bendahara',
      'Bendahara',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('Fits cleanly with iPhone SafeArea insets (430x932)', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(430, 932);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(430, 932),
          padding: EdgeInsets.only(top: 59, bottom: 34),
        ),
        child: GetMaterialApp(
          home: Scaffold(
            body: DashboardScreen(),
            bottomNavigationBar: const SizedBox(height: 70 + 34),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final scrollable = find.byType(Scrollable);
    expect(tester.state<ScrollableState>(scrollable).position.maxScrollExtent, 0.0);
  });

  testWidgets('Falls back cleanly without overflow on ultra-short height (640x380)', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(640, 380);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: DashboardScreen(),
          bottomNavigationBar: const SizedBox(height: 70),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Bendahara'), findsOneWidget);
  });
}
