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
    // 데이터 로딩 스피너는 계속 애니메이션되므로 pumpAndSettle 대신
    // 유한한 시간만 흘려보내 mock 데이터 로딩이 끝나길 기다린다.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('틀다'), findsOneWidget);
    expect(find.text('영상'), findsOneWidget);
    expect(find.text('기사'), findsOneWidget);
    expect(find.text('타임라인'), findsOneWidget);
    expect(find.text('스크랩'), findsOneWidget);
    expect(find.text('마이페이지'), findsOneWidget);
  });
}
