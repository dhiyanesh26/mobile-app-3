import 'package:flutter_test/flutter_test.dart';

import 'package:checksafe/app.dart';
import 'package:checksafe/models/safety_models.dart';
import 'package:checksafe/providers/checksafe_controller.dart';
import 'package:checksafe/widgets/checksafe_logo.dart';

void main() {
  group('SafetyChecklist model', () {
    test('calculates progress and serializes to/from JSON', () {
      const checklist = SafetyChecklist(
        id: 'test-1',
        title: 'Test Safety',
        subtitle: 'Unit test checklist',
        category: SafetyCategory.home,
        items: [
          CheckItem(id: '1', title: 'Item A', isChecked: true),
          CheckItem(id: '2', title: 'Item B'),
        ],
      );

      expect(checklist.completedCount, 1);
      expect(checklist.totalCount, 2);
      expect(checklist.scorePercent, 50);
      expect(checklist.isCompleted, isFalse);

      final roundTripped = SafetyChecklist.fromJson(checklist.toJson());
      expect(roundTripped.id, checklist.id);
      expect(roundTripped.title, checklist.title);
      expect(roundTripped.items.length, 2);
      expect(roundTripped.scorePercent, 50);
    });
  });

  group('Splash & Welcome flow', () {
    testWidgets('shows splash, then welcome screen, then enters app on Get Started',
        (tester) async {
      final controller = CheckSafeController();
      await tester.pumpWidget(
        CheckSafeApp(
          controller: controller,
          splashDuration: const Duration(milliseconds: 500),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(CheckSafeLogo), findsOneWidget);
      expect(find.text('CheckSafe'), findsOneWidget);
      expect(find.text('Check smart. Stay protected.'), findsOneWidget);
      expect(find.text('Offline-first • Local & Secure'), findsOneWidget);

      // Advance past splash duration and cross-fade into WelcomeScreen
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Your Workplace Safety Partner'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      // Tap Get Started to enter dashboard
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(controller.hasSeenWelcome, isTrue);
      expect(find.text('Safety Readiness'), findsOneWidget);
    });
  });

  group('CheckSafeApp widget shell', () {
    testWidgets('renders CheckSafe dashboard and navigation tabs', (tester) async {
      final controller = CheckSafeController();
      await tester.pumpWidget(
        CheckSafeApp(
          controller: controller,
          showSplash: false,
          showWelcome: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CheckSafe'), findsOneWidget);
      expect(find.text('Safety Readiness'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Checks'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('navigates across tabs cleanly', (tester) async {
      final controller = CheckSafeController();
      await tester.pumpWidget(
        CheckSafeApp(
          controller: controller,
          showSplash: false,
          showWelcome: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Checks'));
      await tester.pumpAndSettle();
      expect(find.text('Safety Checklists'), findsOneWidget);

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('Verification History'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings & Guide'), findsOneWidget);
    });

    testWidgets('opens checklist detail, toggles item, and saves to history', (tester) async {
      final controller = CheckSafeController();
      final initialLogs = controller.logs.length;

      await tester.pumpWidget(
        CheckSafeApp(
          controller: controller,
          showSplash: false,
          showWelcome: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Home Night Lockup').first);
      await tester.pumpAndSettle();

      expect(find.text('Checklist Items'), findsOneWidget);
      await tester.tap(find.text('Outdoor lights & alarm armed'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save check to history'));
      await tester.pumpAndSettle();

      expect(controller.logs.length, initialLogs + 1);
    });
  });
}
