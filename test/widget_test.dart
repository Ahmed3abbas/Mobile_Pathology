// ============================================================================
// File: test/widget_test.dart
// Purpose: Widget test for Pathology Module application.
// Use: Verifies app boots successfully and navigation tabs render as expected.
// ============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:pathology_app/main.dart';

void main() {
  testWidgets('Pathology App loads properly and renders core tabs', (WidgetTester tester) async {
    // Build the Pathology App
    await tester.pumpWidget(const PathologyApp());

    // Verify title and navigation destinations exist
    expect(find.text('Pathology Lab Module'), findsOneWidget);
    expect(find.text('1. Test Master'), findsOneWidget);
    expect(find.text('2. Test Orders'), findsOneWidget);
    expect(find.text('3. Result Entry'), findsOneWidget);
  });
}
