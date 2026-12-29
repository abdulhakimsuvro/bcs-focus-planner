import 'package:bcs_focus_planner/data/storage_service.dart';
import 'package:bcs_focus_planner/main.dart';
import 'package:bcs_focus_planner/providers/app_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Flip Clock Focus Planner renders cleanly', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.init();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
        ],
        child: const BcsFocusApp(),
      ),
    );
    await tester.pump();

    // Verify start focus pill is visible
    expect(find.textContaining('25m'), findsOneWidget);
  });
}
