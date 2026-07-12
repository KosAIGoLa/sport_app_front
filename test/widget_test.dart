import 'package:flutter_test/flutter_test.dart';
import 'package:sport/main.dart';

void main() {
  testWidgets('App loads live tab', (WidgetTester tester) async {
    await tester.pumpWidget(const SportApp());
    await tester.pumpAndSettle();

    expect(find.text('直播'), findsWidgets);
    expect(find.text('推荐'), findsOneWidget);
    expect(find.text('搜索主播/直播'), findsOneWidget);
  });
}
