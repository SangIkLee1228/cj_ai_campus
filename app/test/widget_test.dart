import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:viewspectrum/app.dart';

void main() {
  testWidgets('Home screen loads with bottom navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: ViewSpectrumApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('뷰스펙트럼'), findsOneWidget);
    expect(find.text('홈'), findsOneWidget);
    expect(find.text('타임라인'), findsOneWidget);
    expect(find.text('스크랩'), findsOneWidget);
    expect(find.text('마이페이지'), findsOneWidget);
  });
}
