import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/home_screen.dart';

void main() {
  testWidgets('typing full word keeps text and focus while filtering', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    final queries = <String>[];
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF173B63),
          body: StatefulBuilder(
            builder: (context, setState) => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  HomeSearchField(
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: (value) {
                      queries.add(value);
                      // Rebuild like Home does on every keystroke.
                      setState(() {});
                    },
                    onClear: () {
                      controller.clear();
                      setState(() {});
                    },
                  ),
                  Text('query:${controller.text}'),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('home-search-field')));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    for (final partial in ['D', 'De', 'Del', 'Dell']) {
      await tester.enterText(
        find.byKey(const ValueKey('home-search-field')),
        partial,
      );
      await tester.pump();
      expect(controller.text, partial);
      expect(focusNode.hasFocus, isTrue, reason: 'focus lost at "$partial"');
    }
    expect(queries.last, 'Dell');
    expect(find.text('query:Dell'), findsOneWidget);
  });
}
