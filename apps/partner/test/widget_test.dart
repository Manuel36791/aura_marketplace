import 'package:core_di/core_di.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partner/app.dart';
import 'package:partner/core/di/injection.dart';
import 'package:partner/flavors.dart';

void main() {
  setUpAll(() async {
    F.appFlavor = Flavor.dev;
    await configureDependencies(F.appFlavor.name);
  });

  tearDownAll(() async => getIt.reset());

  testWidgets('app boots and displays partner catalog with flavor title', (
    tester,
  ) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.text('(DEV) Aura Partner'), findsOneWidget);
    expect(find.text('Widget A'), findsOneWidget);
  });
}
