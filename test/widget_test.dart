import 'package:flutter_test/flutter_test.dart';
import 'package:veneers_app/app.dart';

void main() {
  testWidgets('app builds', (tester) async {
    await tester.pumpWidget(const VeneersApp());
    expect(find.text('1-800-VENEERS'), findsOneWidget);
  });
}
