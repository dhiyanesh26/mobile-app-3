import 'package:flutter_test/flutter_test.dart';

import 'package:checksafe/app.dart';
import 'package:checksafe/models/safety_models.dart';
import 'package:checksafe/providers/checksafe_controller.dart';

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

  group('CheckSafeApp widget shell', () {
    testWidgets('renders CheckSafe dashboard and navigation tabs', (tester) async {
      final controller = CheckSafeController();
      await tester.pumpWidget(CheckSafeApp(controller: controller));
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
      await tester.pumpWidget(CheckSafeApp(controller: controller));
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

      await tester.pumpWidget(CheckSafeApp(controller: controller));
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
