import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pterodactyl_mobile/src/core/theme/app_theme.dart';
import 'package:pterodactyl_mobile/src/features/components/custom/server_view/console_log_view.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/console_line.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:xterm/xterm.dart';

void main() {
  testWidgets('renders empty console with black surface', (tester) async {
    await tester.pumpWidget(_app(const <ConsoleLine>[]));

    expect(find.byKey(const Key('console-log-empty')), findsOneWidget);
    expect(find.text('Waiting for logs...'), findsOneWidget);
    expect(find.text('0/5000'), findsOneWidget);
    expect(_consoleDecoration(tester).color, Colors.black);
  });

  testWidgets('renders logs with read-only terminal theme', (tester) async {
    final lines = <ConsoleLine>[
      ConsoleLine.parseAnsi('[23:05:31 INFO]: hello\r\n'),
    ];

    await tester.pumpWidget(_app(lines));
    await tester.pump();

    final terminalView = tester.widget<TerminalView>(
      find.byKey(const Key('console-log-terminal')),
    );

    expect(find.text('1/5000'), findsOneWidget);
    expect(terminalView.readOnly, isTrue);
    expect(terminalView.autoResize, isTrue);
    expect(terminalView.theme.background, Colors.black);
    expect(terminalView.theme.foreground, Colors.white);
    expect(terminalView.textStyle.fontFamily, 'monospace');
  });

  testWidgets('keeps terminal instance stable across identical rebuilds', (
    tester,
  ) async {
    final lines = <ConsoleLine>[
      ConsoleLine.parseAnsi('[23:05:31 INFO]: hello\r\n'),
    ];

    await tester.pumpWidget(_app(lines));
    final before = tester
        .widget<TerminalView>(find.byKey(const Key('console-log-terminal')))
        .terminal;

    await tester.pumpWidget(_app(lines));
    final after = tester
        .widget<TerminalView>(find.byKey(const Key('console-log-terminal')))
        .terminal;

    expect(identical(before, after), isTrue);
  });
}

Widget _app(List<ConsoleLine> lines) {
  return ShadApp(
    theme: AppTheme.light(),
    home: Scaffold(body: ConsoleLogView(lines: lines)),
  );
}

BoxDecoration _consoleDecoration(WidgetTester tester) {
  final container = tester.widget<Container>(
    find
        .descendant(
          of: find.byType(ConsoleLogView),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration! as BoxDecoration).color == Colors.black,
          ),
        )
        .first,
  );
  return container.decoration! as BoxDecoration;
}
