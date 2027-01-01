
import 'package:flutter_test/flutter_test.dart';
import 'package:ecoreward/main.dart';

void main() {
  testWidgets('EcoReward login screen test',
      (WidgetTester tester) async {

    await tester.pumpWidget(const EcoRewardApp());

    expect(find.text('EcoReward'), findsOneWidget);
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('LOGIN'), findsOneWidget);
  });
}
