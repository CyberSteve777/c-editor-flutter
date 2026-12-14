import 'package:c_editor/widgets/animated_extended_fab.dart';
import 'package:c_editor/widgets/first_viewport_fab_clearance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Harness extends StatefulWidget {
  const _Harness({
    required this.grid,
    required this.count,
    this.initialScrollOffset = 0,
    this.filterToken = '',
  });
  final bool grid;
  final int count;
  final double initialScrollOffset;
  final String filterToken;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late final controller = ScrollController(
    initialScrollOffset: widget.initialScrollOffset,
  )..addListener(() => setState(() {}));
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: FirstViewportFabClearance(
      controller: controller,
      itemCount: widget.count,
      actionVisible: controller.hasClients
          ? controller.offset <= 0
          : widget.initialScrollOffset <= 0,
      visibilityResetToken: widget.filterToken,
      listPadding: const EdgeInsets.all(16),
      floatingActionBuilder: (visible) => AnimatedExtendedFab(
        visible: visible,
        label: 'Create another item',
        icon: Icons.add,
        onPressed: () {},
      ),
      builder: (context, padding, lastKey) {
        Widget item(BuildContext context, int index) => SizedBox(
          key: index == widget.count - 1 ? lastKey : null,
          height: 80,
          child: Card(child: Center(child: Text('Item $index'))),
        );
        return Column(
          children: [
            const SizedBox(height: 56, child: Text('Filters')),
            Expanded(
              child: widget.grid
                  ? GridView.builder(
                      controller: controller,
                      padding: padding,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisExtent: 80,
                          ),
                      itemCount: widget.count,
                      itemBuilder: item,
                    )
                  : ListView.builder(
                      controller: controller,
                      padding: padding,
                      itemExtent: 80,
                      itemCount: widget.count,
                      itemBuilder: item,
                    ),
            ),
          ],
        );
      },
    ),
  );
}

Finder _scroll(bool grid) => find.byType(grid ? GridView : ListView);
EdgeInsets _padding(WidgetTester tester, bool grid) =>
    (grid
            ? tester.widget<GridView>(_scroll(grid)).padding
            : tester.widget<ListView>(_scroll(grid)).padding)!
        as EdgeInsets;

void main() {
  testWidgets(
    'a button first revealed after filtering measures its animated height',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(480, 328);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: _Harness(grid: false, count: 30, initialScrollOffset: 200),
        ),
      );
      await tester.pumpAndSettle();
      final state = tester.state<_HarnessState>(find.byType(_Harness));
      expect(state.controller.offset, 200);
      expect(find.byType(FloatingActionButton).hitTestable(), findsNothing);
      expect(_padding(tester, false).bottom, 16);

      // Keep the page and controller alive, just as changing a picker filter
      // does, then reset its remembered position to reveal the action.
      state.controller.jumpTo(0);
      await tester.pumpWidget(
        const MaterialApp(
          home: _Harness(grid: false, count: 3, initialScrollOffset: 200),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton).hitTestable(), findsOneWidget);
      expect(_padding(tester, false).bottom, greaterThan(16));
      expect(state.controller.position.maxScrollExtent, greaterThan(0));
      expect(state.controller.offset, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a changed filter restores a hidden action with the same count', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(480, 328);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: _Harness(grid: false, count: 3)),
    );
    await tester.pumpAndSettle();
    await tester.drag(_scroll(false), const Offset(0, -500));
    await tester.pumpAndSettle();

    final upward = await tester.startGesture(tester.getCenter(_scroll(false)));
    await upward.moveBy(const Offset(0, 20));
    await tester.pump(const Duration(milliseconds: 400));
    await upward.up();
    await tester.pumpAndSettle();
    final state = tester.state<_HarnessState>(find.byType(_Harness));
    expect(find.byType(FloatingActionButton).hitTestable(), findsNothing);
    expect(_padding(tester, false).bottom, 16);
    expect(state.controller.position.maxScrollExtent, 0);

    await tester.pumpWidget(
      const MaterialApp(
        home: _Harness(grid: false, count: 3, filterToken: 'new-query'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton).hitTestable(), findsOneWidget);
    expect(_padding(tester, false).bottom, greaterThan(16));
    expect(state.controller.position.maxScrollExtent, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  for (final grid in [false, true]) {
    for (final kind in ['roomy', 'full', 'long']) {
      testWidgets(
        '${grid ? 'grid' : 'list'} $kind only adds clearance for an overlapping first viewport',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          final shortCount = grid ? 4 : 3;
          final firstHeight = 56.0 + 32 + (grid ? 160 : 240);
          tester.view.physicalSize = Size(
            480,
            kind == 'roomy' ? 800 : firstHeight,
          );
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              home: _Harness(
                grid: grid,
                count: kind == 'long' ? 30 : shortCount,
              ),
            ),
          );
          await tester.pumpAndSettle();
          final state = tester.state<_HarnessState>(find.byType(_Harness));
          final originalButton = tester.getRect(
            find.byType(FloatingActionButton),
          );
          expect(
            originalButton.width,
            greaterThan(56),
            reason: 'Measure the extended action, not a square placeholder',
          );
          if (kind == 'full') {
            expect(
              state.controller.offset,
              0,
              reason: 'Initial clearance must not force the page to scroll',
            );
            expect(_padding(tester, grid).bottom, greaterThan(16));
            expect(state.controller.position.maxScrollExtent, greaterThan(0));
            await tester.drag(_scroll(grid), const Offset(0, -500));
            await tester.pumpAndSettle();
            expect(
              find.byType(FloatingActionButton).hitTestable(),
              findsOneWidget,
            );
            expect(
              _padding(tester, grid).bottom,
              greaterThan(16),
              reason: 'The action keeps its own row while scrolling into it',
            );
            final last = find.text('Item ${shortCount - 1}');
            expect(tester.getRect(last).bottom, lessThan(originalButton.top));
            final upward = await tester.startGesture(
              tester.getCenter(_scroll(grid)),
            );
            await upward.moveBy(const Offset(0, 20));
            await tester.pump(const Duration(milliseconds: 400));
            expect(
              find.byType(FloatingActionButton).hitTestable(),
              findsNothing,
            );
            expect(_padding(tester, grid).bottom, 16);
            expect(state.controller.position.maxScrollExtent, 0);
            await upward.up();
            await tester.pumpAndSettle();
            await tester.pump(const Duration(seconds: 1));
            expect(
              find.byType(FloatingActionButton).hitTestable(),
              findsNothing,
              reason:
                  'Clamping the short list to zero must not reveal the action',
            );
            expect(_padding(tester, grid).bottom, 16);

            // The now-unscrollable short list still accepts another deliberate
            // gesture toward its end to restore access to the action.
            final downward = await tester.startGesture(
              tester.getCenter(_scroll(grid)),
            );
            await downward.moveBy(const Offset(0, -40));
            await tester.pump();
            await downward.up();
            await tester.pumpAndSettle();
            expect(_padding(tester, grid).bottom, greaterThan(16));
            state.controller.jumpTo(0);
            await tester.pumpAndSettle();
            expect(
              find.byType(FloatingActionButton).hitTestable(),
              findsOneWidget,
            );
          } else {
            expect(_padding(tester, grid).bottom, 16);
            if (kind == 'long') {
              state.controller.jumpTo(
                state.controller.position.maxScrollExtent,
              );
              await tester.pumpAndSettle();
              expect(_padding(tester, grid).bottom, 16);
              expect(
                find.byType(FloatingActionButton).hitTestable(),
                findsNothing,
              );
            } else {
              expect(state.controller.position.maxScrollExtent, 0);
            }
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
