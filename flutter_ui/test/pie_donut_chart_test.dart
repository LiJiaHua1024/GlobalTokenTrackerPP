import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:globaltokentracker_ui/widgets/charts/pie_donut_chart.dart';

void main() {
  group('PieDonutChart compact labels', () {
    test('shortens long provider-qualified ids and disambiguates collisions', () {
      final labels = buildCompactChartLabels([
        'custom_provider:magpie/fireworks-nexus~accounts~fireworks~routers~deepseek-v4.1-flash-1214',
        'custom_provider:magpie/routerplus~deepseek~deepseek-v4.1-flash-1214',
        'gemini-4-neon',
        'claude-sonnet-5-6-medium',
      ]);
      expect(labels[0], 'deepseek-v4.1-flash-1214 (fireworks-nexus)');
      expect(labels[1], 'deepseek-v4.1-flash-1214 (routerplus)');
      expect(labels[2], 'gemini-4-neon');
      expect(labels[3], 'claude-sonnet-5-6-medium');
    });

    testWidgets('renders long model ids compactly without overflow', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const rawLong =
          'custom_provider:magpie/fireworks-nexus~accounts~fireworks~routers~deepseek-v4.1-flash-1214';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 520,
                height: 420,
                child: PieDonutChart(
                  title: '按模型 · Token 用量',
                  centerUnit: 'Tokens',
                  items: [
                    PieDonutChartItem(label: rawLong, value: 46000000),
                    PieDonutChartItem(
                      label:
                          'custom_provider:magpie/routerplus~deepseek~deepseek-v4.1-flash-1214',
                      value: 10100000,
                    ),
                    PieDonutChartItem(label: 'gemini-4-neon', value: 22500000),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.textContaining('deepseek-v4.1-flash-1214 (fireworks-nexus)'),
        findsOneWidget,
      );
      expect(
        find.textContaining('deepseek-v4.1-flash-1214 (routerplus)'),
        findsOneWidget,
      );
      expect(find.text(rawLong), findsNothing);
      expect(find.byTooltip(rawLong), findsOneWidget);
    });
  });
}
