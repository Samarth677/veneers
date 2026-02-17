import 'package:flutter_test/flutter_test.dart';
import 'package:veneers_app/app.dart';
import 'package:veneers_app/core/router.dart';

void main() {
  testWidgets('app builds', (tester) async {
    await tester.pumpWidget(VeneersApp(router: createRouter()));
    expect(find.text('1-800-VENEERS'), findsOneWidget);
  });
}
