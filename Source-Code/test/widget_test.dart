import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

    test('evaluates Safe, Needs Attention, and Critical inspection statuses', () {
      expect(
        InspectionResultStatusX.evaluate(
          passedCount: 10,
          flaggedCount: 0,
          totalCount: 10,
        ),
        InspectionResultStatus.safe,
      );
      expect(
        InspectionResultStatusX.evaluate(
          passedCount: 8,
          flaggedCount: 2,
          totalCount: 10,
        ),
        InspectionResultStatus.needsAttention,
      );
      expect(
        InspectionResultStatusX.evaluate(
          passedCount: 7,
          flaggedCount: 3,
          totalCount: 10,
        ),
        InspectionResultStatus.critical,
      );
      expect(
        InspectionResultStatusX.evaluate(
          passedCount: 1,
          flaggedCount: 2,
          totalCount: 3,
        ),
        InspectionResultStatus.critical,
      );
    });
  });

  group('Splash, Welcome & Login flow', () {
    testWidgets('progresses from splash to welcome to login to dashboard',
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

      // Advance past splash duration into WelcomeScreen
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Your Workplace Safety Partner'), findsOneWidget);
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(controller.hasSeenWelcome, isTrue);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Forgot Password?'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);

      // Enter valid credentials and sign in
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'alex@company.com');
      await tester.enterText(fields.at(1), 'safety123');
      await tester.tap(find.text('Login'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(controller.isLoggedIn, isTrue);
      expect(controller.userEmail, 'alex@company.com');
      expect(find.text('Welcome, Alex!'), findsOneWidget);
      expect(find.text('Safety Readiness'), findsOneWidget);
    });

    testWidgets('validates login fields and opens forgot password dialog',
        (tester) async {
      final controller = CheckSafeController();
      await tester.pumpWidget(
        CheckSafeApp(
          controller: controller,
          showSplash: false,
          showWelcome: false,
          showLogin: true,
        ),
      );
      await tester.pumpAndSettle();

      // Empty submit shows validation errors
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your email address'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);

      // Forgot password dialog works
      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();
      expect(find.text('Reset password'), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        ),
        'alex@company.com',
      );
      await tester.tap(find.text('Send reset link'));
      await tester.pumpAndSettle();

      expect(
        find.text('Demo mode: reset instructions simulated for alex@company.com'),
        findsOneWidget,
      );
    });

    testWidgets('navigates to register, validates fields, and creates account',
        (tester) async {
      final controller = CheckSafeController();
      await tester.pumpWidget(
        CheckSafeApp(
          controller: controller,
          showSplash: false,
          showWelcome: false,
          showLogin: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      expect(find.text('Join CheckSafe'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm Password'), findsOneWidget);

      // Submit mismatched passwords first
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Maya Patel');
      await tester.enterText(fields.at(1), 'maya@company.com');
      await tester.enterText(fields.at(2), '+1 555 234 5678');
      await tester.enterText(fields.at(3), 'safety123');
      await tester.enterText(fields.at(4), 'mismatch');

      await tester.ensureVisible(find.text('Create Account').last);
      await tester.tap(find.text('Create Account').last);
      await tester.pumpAndSettle();
      expect(find.text('Passwords do not match'), findsOneWidget);

      // Fix confirm password and submit
      await tester.enterText(fields.at(4), 'safety123');
      await tester.tap(find.text('Create Account').last);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(controller.isLoggedIn, isTrue);
      expect(controller.userName, 'Maya Patel');
      expect(controller.userEmail, 'maya@company.com');
      expect(controller.userPhone, '+1 555 234 5678');
      expect(find.text('Welcome, Maya Patel!'), findsOneWidget);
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
          showLogin: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CheckSafe'), findsOneWidget);
      expect(find.text('Safety Readiness'), findsOneWidget);
      expect(find.text('Completed Inspections'), findsOneWidget);
      expect(find.text('Pending Safety Actions'), findsOneWidget);
      expect(find.text('${controller.completedInspectionsCount}'), findsOneWidget);
      expect(find.text('${controller.pendingSafetyActionsCount}'), findsOneWidget);
      expect(find.text('Safety Inspection'), findsOneWidget);
      expect(find.text('Emergency Guide'), findsOneWidget);
      expect(find.text('Checklist'), findsOneWidget);
      expect(find.text('Safety Tips'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Inspections'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Checklist'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Profile'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('opens Safety Inspection, Emergency Guide, Safety Tips, and Profile',
        (tester) async {
      final controller = CheckSafeController();
      await tester.pumpWidget(
        CheckSafeApp(
          controller: controller,
          showSplash: false,
          showWelcome: false,
          showLogin: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Safety Inspection'));
      await tester.tap(find.text('Safety Inspection'));
      await tester.pumpAndSettle();
      expect(find.text('Inspection Categories'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Emergency Guide'));
      await tester.tap(find.text('Emergency Guide'));
      await tester.pumpAndSettle();
      expect(find.text('Step-by-Step Instructions'), findsOneWidget);
      expect(find.text('Evacuation & Assembly Points'), findsOneWidget);
      expect(find.text('Primary Assembly Point — North Courtyard'), findsOneWidget);
      expect(find.text('Exit Instructions'), findsOneWidget);
      expect(find.text('Fire Emergency'), findsOneWidget);
      expect(find.text('Raise the alarm'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Medical Emergency'), 250);
      expect(find.text('Medical Emergency'), findsOneWidget);
      expect(find.text('Check the scene'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Electrical Emergency'), 250);
      expect(find.text('Electrical Emergency'), findsOneWidget);
      expect(find.text('Stay at a safe distance'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Complete headcount'), 250);
      expect(find.text('Evacuation'), findsWidgets);
      expect(find.text('Stop work immediately'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('View All Workplace Contacts'),
        -250,
      );
      await tester.tap(find.text('View All Workplace Contacts'));
      await tester.pumpAndSettle();
      expect(find.text('Emergency Contacts'), findsOneWidget);
      expect(find.text('Public Emergency Services'), findsOneWidget);
      expect(find.text('Workplace Safety Contacts'), findsOneWidget);
      expect(find.text('Site Safety Officer'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Safety Tips'));
      await tester.tap(find.text('Safety Tips'));
      await tester.pumpAndSettle();
      expect(find.text('Tip of the Day'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Profile'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Account Details'), findsOneWidget);
    });

    testWidgets('navigates across bottom navigation tabs cleanly', (tester) async {
      final controller = CheckSafeController();
      await tester.pumpWidget(
        CheckSafeApp(
          controller: controller,
          showSplash: false,
          showWelcome: false,
          showLogin: false,
        ),
      );
      await tester.pumpAndSettle();

      final navBar = find.byType(NavigationBar);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(of: navBar, matching: find.text('Inspections')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Inspection Areas'), 200);
      expect(find.text('Inspection Areas'), findsOneWidget);

      await tester.tap(find.descendant(of: navBar, matching: find.text('Checklist')));
      await tester.pumpAndSettle();
      expect(find.text('Safety Checklists'), findsOneWidget);

      await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
      await tester.pumpAndSettle();
      expect(find.text('Account Details'), findsOneWidget);
      expect(find.text('App Settings'), findsOneWidget);
      expect(find.text('Help & Support'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
      expect(find.text('Inspection History'), findsOneWidget);
      expect(find.text('Settings & Guide'), findsOneWidget);

      await tester.tap(find.text('Inspection History'));
      await tester.pumpAndSettle();
      expect(find.text('Inspection History'), findsOneWidget);
      expect(find.text('Workspace Opening'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Safety Report'));
      await tester.pumpAndSettle();
      expect(find.text('Workplace Safety Summary'), findsOneWidget);
      expect(find.text('Inspection Results'), findsOneWidget);
      expect(find.textContaining('Pending Actions'), findsOneWidget);
      expect(find.textContaining('Completed Tasks'), findsOneWidget);
    });

    testWidgets('opens checklist detail, toggles item, and saves to history',
        (tester) async {
      final controller = CheckSafeController();
      final initialLogs = controller.logs.length;

      await tester.pumpWidget(
        CheckSafeApp(
          controller: controller,
          showSplash: false,
          showWelcome: false,
          showLogin: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Home Night Lockup').first, 250);
      await tester.tap(find.text('Home Night Lockup').first);
      await tester.pumpAndSettle();

      expect(find.text('Checklist Items'), findsOneWidget);
      await tester.tap(find.text('Outdoor lights & alarm armed'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save check to history'));
      await tester.pumpAndSettle();

      expect(controller.logs.length, initialLogs + 1);
    });

    testWidgets('adds, edits, and deletes safety follow-up tasks',
        (tester) async {
      final controller = CheckSafeController();
      await tester.pumpWidget(
        CheckSafeApp(
          controller: controller,
          showSplash: false,
          showWelcome: false,
          showLogin: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Safety Follow-Up Tasks').first,
        250,
      );
      await tester.tap(find.text('Safety Follow-Up Tasks').first);
      await tester.pumpAndSettle();

      // Add task with High priority
      await tester.tap(find.text('Add task'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Inspect stairwell handrail',
      );
      await tester.tap(find.text('High'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Inspect stairwell handrail'), findsOneWidget);
      expect(find.text('High Priority'), findsWidgets);

      // Edit task to Low priority
      await tester.tap(find.byTooltip('Edit task').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Tighten stairwell handrail',
      );
      await tester.tap(find.text('Low'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Tighten stairwell handrail'), findsOneWidget);
      expect(find.text('Low Priority'), findsWidgets);

      // Delete task
      await tester.tap(find.byTooltip('Delete task').last);
      await tester.pumpAndSettle();
      expect(find.text('Tighten stairwell handrail'), findsNothing);
    });

    testWidgets('completes workplace inspection questions and saves log',
        (tester) async {
      final controller = CheckSafeController();
      final initialLogs = controller.logs.length;

      await tester.pumpWidget(
        CheckSafeApp(
          controller: controller,
          showSplash: false,
          showWelcome: false,
          showLogin: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Inspections'),
        ),
      );
      await tester.pumpAndSettle();

      // Verify all five inspection categories are shown
      expect(find.text('Inspection Categories'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Emergency Exits'), 150);
      expect(find.text('Fire Safety'), findsOneWidget);
      expect(find.text('Electrical Safety'), findsOneWidget);
      expect(find.text('First Aid'), findsOneWidget);
      expect(find.text('Workplace Cleanliness'), findsOneWidget);
      expect(find.text('Emergency Exits'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Start Safety Inspection'), -200);
      await tester.tap(find.text('Start Safety Inspection'));
      await tester.pumpAndSettle();

      expect(find.text('Workplace Inspection'), findsOneWidget);
      expect(find.text('Safety Condition Questions'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Warehouse Bay 2');

      // Verify pinned inspection progress bar starts at 0%
      expect(find.text('Inspection Progress'), findsOneWidget);
      expect(find.text('0% completed'), findsOneWidget);

      // Verify Yes, No, and Not Applicable options are rendered
      expect(find.text('Yes'), findsWidgets);
      expect(find.text('No'), findsWidgets);
      expect(find.text('Not Applicable'), findsWidgets);

      // Answer first question as Yes, second as No
      await tester.tap(find.text('Yes').first);
      await tester.pumpAndSettle();
      expect(find.text('10% completed'), findsOneWidget);

      await tester.ensureVisible(find.text('No').at(1));
      await tester.tap(find.text('No').at(1));
      await tester.pumpAndSettle();
      expect(find.text('20% completed'), findsOneWidget);

      expect(
        find.text('Add hazard note or corrective action...'),
        findsOneWidget,
      );

      // Submit incomplete inspection and confirm dialog
      await tester.tap(find.textContaining('Submit Inspection'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit now'));
      await tester.pumpAndSettle();

      expect(find.text('Inspection Result'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Needs Attention'),
        ),
        findsOneWidget,
      );
      expect(find.text('View Action Plan'), findsOneWidget);
      expect(controller.logs.length, initialLogs + 1);
      expect(
        controller.logs.first.checklistTitle,
        'Workplace Inspection — Warehouse Bay 2',
      );
      expect(
        controller.checklists.first.title,
        'Action Plan — Warehouse Bay 2',
      );
      expect(controller.checklists.first.items.first.isFlagged, isTrue);
      expect(
        controller.checklists.first.items.first.title,
        startsWith('[Failed]'),
      );
    });
  });
}
