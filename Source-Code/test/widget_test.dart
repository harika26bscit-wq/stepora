import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stepora/main.dart';
import 'package:stepora/models/application_record.dart';
import 'package:stepora/state/stepora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Dashboard shows title, welcome message, summary cards, and status overview',
      (WidgetTester tester) async {
    final controller = SteporaController();
    await controller.initialize();

    await tester.pumpWidget(SteporaApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Stepora Dashboard'), findsOneWidget);
    expect(find.textContaining('Welcome back'), findsOneWidget);
    expect(find.text('At a Glance'), findsOneWidget);
    expect(find.text('2 applications need your attention.'), findsOneWidget);

    expect(find.text('Total'), findsOneWidget);
    expect(find.text('In Progress'), findsWidgets);
    expect(find.text('Completed'), findsWidgets);
    expect(find.text('Needs Attention'), findsWidgets);

    expect(find.text('Current-Status Overview'), findsOneWidget);
    expect(find.text('Upcoming Deadlines'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.textContaining('NEXT ACTION'), findsWidgets);
    expect(find.textContaining('Due tomorrow ·'), findsWidgets);
    expect(find.byIcon(ApplicationStatus.inProgress.icon), findsWidgets);
    expect(find.byIcon(ApplicationStatus.completed.icon), findsWidgets);
    expect(find.byIcon(ApplicationStatus.needsAttention.icon), findsWidgets);

    // Seeded data has 6 total records: 2 in progress, 2 completed, 2 needs attention.
    expect(find.text('6'), findsOneWidget);
    expect(find.text('Product Design Fellowship'), findsWidgets);
    expect(find.text('Cloud Systems Internship'), findsWidgets);
    expect(find.text('Mobile Engineering Grant'), findsWidgets);
  });

  testWidgets('Tapping a summary card filters Applications tab', (WidgetTester tester) async {
    final controller = SteporaController();
    await controller.initialize();

    await tester.pumpWidget(SteporaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Needs Attention').first);
    await tester.pumpAndSettle();

    expect(controller.selectedTabIndex, 1);
    expect(controller.selectedFilter, ApplicationStatus.needsAttention);
    expect(find.text('Cloud Systems Internship'), findsOneWidget);
    expect(find.text('Annual Scholarship Renewal'), findsOneWidget);
    expect(find.text('Mobile Engineering Grant'), findsNothing);
  });

  testWidgets('Pressing Enter posts a comment and persists it', (WidgetTester tester) async {
    final controller = SteporaController();
    await controller.initialize();

    await tester.pumpWidget(SteporaApp(controller: controller));
    await tester.pumpAndSettle();

    final target = find.text('Product Design Fellowship').first;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();

    expect(find.text('Application Details'), findsOneWidget);
    expect(find.text('NEXT ACTION'), findsOneWidget);
    expect(find.text('1 doc still needed (Cover note)'), findsOneWidget);
    expect(find.text('Eligibility'), findsOneWidget);
    expect(find.text('Required Documents'), findsOneWidget);
    expect(find.text('2 of 3 ready'), findsOneWidget);
    expect(find.text('Ready'), findsNWidgets(2));
    expect(find.text('Still needed'), findsOneWidget);
    expect(find.text('Process Steps'), findsOneWidget);
    expect(find.text('2 of 4 completed'), findsOneWidget);
    expect(find.text('Current'), findsWidgets);
    expect(find.text('Upcoming'), findsWidgets);
    expect(find.text('Dates & Deadlines'), findsOneWidget);
    expect(find.text('Application Deadline'), findsOneWidget);
    expect(find.text('Submitted / Started'), findsOneWidget);
    expect(find.text('Last Updated'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);

    // Move active stage to Step 4 and verify timeline count updates.
    final stepFour = find.text('Final decision & cohort onboarding');
    await tester.ensureVisible(stepFour);
    await tester.pumpAndSettle();
    await tester.tap(stepFour);
    await tester.pumpAndSettle();

    expect(find.text('3 of 4 completed'), findsOneWidget);

    // Mark remaining document as Ready and verify progress AND next action context update.
    final coverNote = find.text('Cover note');
    await tester.ensureVisible(coverNote);
    await tester.pumpAndSettle();
    await tester.tap(coverNote);
    await tester.pumpAndSettle();

    expect(find.text('3 of 3 ready'), findsOneWidget);
    expect(find.text('All required documents are ready.'), findsOneWidget);
    expect(
      find.text('Step 4 of 4: Final decision & cohort onboarding'),
      findsOneWidget,
    );

    final commentField = find.widgetWithText(TextField, 'Add a note or comment...');
    await tester.ensureVisible(commentField);
    await tester.pumpAndSettle();
    expect(commentField, findsOneWidget);

    await tester.enterText(commentField, 'Followed up with hiring team');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.text('Followed up with hiring team'), findsOneWidget);
    final updated = controller.findById('app-1');
    expect(updated?.comments.first.text, 'Followed up with hiring team');
  });

  testWidgets('Changing status updates counts and overview dynamically',
      (WidgetTester tester) async {
    final controller = SteporaController();
    await controller.initialize();

    expect(controller.needsAttentionCount, 2);
    expect(controller.completedCount, 2);

    await controller.updateStatus('app-2', ApplicationStatus.completed);

    expect(controller.needsAttentionCount, 1);
    expect(controller.completedCount, 3);
  });

  testWidgets('Record cards expose clear View, Edit, and Delete actions and improved forms',
      (WidgetTester tester) async {
    final controller = SteporaController();
    await controller.initialize();

    await tester.pumpWidget(SteporaApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('View'), findsWidgets);
    expect(find.text('Edit'), findsWidgets);
    expect(find.text('Delete'), findsWidgets);

    // Open Add Process form.
    await tester.tap(find.text('Add Application'));
    await tester.pumpAndSettle();

    expect(find.text('Add Process'), findsOneWidget);
    expect(find.text('Save Process'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Open Edit Process form directly from a card.
    final editButton = find.text('Edit').first;
    await tester.ensureVisible(editButton);
    await tester.pumpAndSettle();
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    expect(find.text('Edit Process'), findsOneWidget);
    expect(find.text('CURRENT RECORD'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    // Editing a field shows Unsaved changes and Reset restores original text.
    final nameField = find.widgetWithText(
      TextFormField,
      'Application / process name *',
    );
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'Updated Fellowship Title');
    await tester.pumpAndSettle();

    expect(find.text('Unsaved changes'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);

    final resetButton = find.text('Reset');
    await tester.ensureVisible(resetButton);
    await tester.pumpAndSettle();
    await tester.tap(resetButton);
    await tester.pumpAndSettle();

    expect(find.text('Unsaved changes'), findsNothing);
  });

  testWidgets('Validation shows plain-language errors and preserves entered values',
      (WidgetTester tester) async {
    final controller = SteporaController();
    await controller.initialize();

    await tester.pumpWidget(SteporaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Application'));
    await tester.pumpAndSettle();

    // Fill optional organization before leaving name too short.
    final orgField = find.widgetWithText(TextFormField, 'Organization');
    await tester.ensureVisible(orgField);
    await tester.enterText(orgField, 'Bright Future Lab');
    await tester.pumpAndSettle();

    // Try saving with empty process name.
    await tester.tap(find.text('Save Process'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Enter a name for this process so you can find it on your dashboard.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Everything you entered has been kept.'), findsOneWidget);
    // Entered organization text must remain intact.
    expect(find.text('Bright Future Lab'), findsOneWidget);

    // Fix the name and confirm the inline error clears.
    final nameField = find.widgetWithText(
      TextFormField,
      'Application / process name *',
    );
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'Summer Lab Fellowship');
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Enter a name for this process so you can find it on your dashboard.',
      ),
      findsNothing,
    );
  });

  testWidgets('Main navigation switches cleanly across Dashboard, Records, Deadlines, and Settings on small screens',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = SteporaController();
    await controller.initialize();

    await tester.pumpWidget(SteporaApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Records'), findsOneWidget);
    expect(find.text('Deadlines'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Deadlines'));
    await tester.pumpAndSettle();
    expect(controller.selectedTabIndex, 2);
    expect(find.text('Overdue & Due Today'), findsOneWidget);
    expect(find.text('Due This Week (Next 7 Days)'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(controller.selectedTabIndex, 3);
    expect(find.text('Appearance'), findsOneWidget);
  });

  testWidgets('Search field shows clear hint, live matches, and friendly no-matches state',
      (WidgetTester tester) async {
    final controller = SteporaController();
    await controller.initialize();

    await tester.pumpWidget(SteporaApp(controller: controller));
    await tester.pumpAndSettle();

    // Quick Search button on Dashboard navigates directly to Records.
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(controller.selectedTabIndex, 1);

    final searchField = find.widgetWithText(
      TextField,
      'Search by application, organization, step, or document...',
    );
    expect(searchField, findsOneWidget);

    // Search matching a document name inside saved records.
    await tester.enterText(searchField, 'transcript');
    await tester.pumpAndSettle();

    expect(find.text('1 match for "transcript"'), findsOneWidget);
    expect(find.text('Cloud Systems Internship'), findsOneWidget);

    // Search with zero matches shows friendly empty state and Clear search button.
    await tester.enterText(searchField, 'nonexistent-keyword-xyz');
    await tester.pumpAndSettle();

    expect(find.text('No matching records found'), findsOneWidget);
    expect(
      find.textContaining('We couldn\'t find anything matching "nonexistent-keyword-xyz"'),
      findsOneWidget,
    );
    final clearBtn = find.text('Clear search');
    await tester.ensureVisible(clearBtn);
    await tester.pumpAndSettle();
    await tester.tap(clearBtn);
    await tester.pumpAndSettle();

    expect(find.text('No matching records found'), findsNothing);
    expect(find.text('Showing all 6 records'), findsOneWidget);
  });

  testWidgets('Status filter bar switches between All, In Progress, Completed, and Needs Attention',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = SteporaController();
    await controller.initialize();

    await tester.pumpWidget(SteporaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Records'));
    await tester.pumpAndSettle();

    expect(find.text('All'), findsOneWidget);
    expect(find.text('In Progress'), findsWidgets);
    expect(find.text('Completed'), findsWidgets);
    expect(find.text('Needs Attention'), findsWidgets);

    // Filter to Completed.
    final completedFilter = find.text('Completed').first;
    await tester.ensureVisible(completedFilter);
    await tester.tap(completedFilter);
    await tester.pumpAndSettle();

    expect(controller.selectedFilter, ApplicationStatus.completed);
    expect(find.text('Showing 2 completed records'), findsOneWidget);
    expect(find.text('Mobile Engineering Grant'), findsOneWidget);
    expect(find.text('Product Design Fellowship'), findsNothing);

    // Switch back to All.
    final allFilter = find.text('All').first;
    await tester.ensureVisible(allFilter);
    await tester.tap(allFilter);
    await tester.pumpAndSettle();

    expect(controller.selectedFilter, isNull);
    expect(find.text('Showing all 6 records'), findsOneWidget);
  });

  testWidgets('Empty states guide next steps and expose Add Process action',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'stepora_applications_v1': '[]',
    });
    final controller = SteporaController();
    await controller.initialize();

    await tester.pumpWidget(SteporaApp(controller: controller));
    await tester.pumpAndSettle();

    // Dashboard empty state.
    expect(find.text('No processes yet'), findsOneWidget);
    expect(find.text('Add Process'), findsOneWidget);
    expect(find.text('Restore sample data'), findsOneWidget);

    // Records empty state.
    await tester.tap(find.text('Records'));
    await tester.pumpAndSettle();
    expect(find.text('Your process list is empty'), findsOneWidget);
    expect(find.text('Add Process'), findsOneWidget);

    // Deadlines empty state.
    await tester.tap(find.text('Deadlines'));
    await tester.pumpAndSettle();
    expect(find.text('No deadlines to track yet'), findsOneWidget);

    // Add Process button opens the Add Process form.
    final addProcessBtn = find.text('Add Process');
    await tester.ensureVisible(addProcessBtn);
    await tester.tap(addProcessBtn);
    await tester.pumpAndSettle();
    expect(find.text('Save Process'), findsOneWidget);
  });
}
