import 'package:flutter/material.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/console_line.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:xterm/xterm.dart';

class ConsoleLogView extends StatefulWidget {
  const ConsoleLogView({super.key, required this.lines});

  final List<ConsoleLine> lines;

  @override
  State<ConsoleLogView> createState() => _ConsoleLogViewState();
}

class _ConsoleLogViewState extends State<ConsoleLogView> {
  static const _maxLines = 5000;
  static const _terminalTheme = TerminalTheme(
    cursor: Colors.white,
    selection: Color(0xFF264F78),
    foreground: Colors.white,
    background: Colors.black,
    black: Color(0xFF000000),
    red: Color(0xFFCD3131),
    green: Color(0xFF0DBC79),
    yellow: Color(0xFFE5E510),
    blue: Color(0xFF2472C8),
    magenta: Color(0xFFBC3FBC),
    cyan: Color(0xFF11A8CD),
    white: Color(0xFFE5E5E5),
    brightBlack: Color(0xFF666666),
    brightRed: Color(0xFFF14C4C),
    brightGreen: Color(0xFF23D18B),
    brightYellow: Color(0xFFF5F543),
    brightBlue: Color(0xFF3B8EEA),
    brightMagenta: Color(0xFFD670D6),
    brightCyan: Color(0xFF29B8DB),
    brightWhite: Colors.white,
    searchHitBackground: Color(0xFF613214),
    searchHitBackgroundCurrent: Color(0xFFB26818),
    searchHitForeground: Colors.white,
  );
  static const _terminalStyle = TerminalStyle(fontSize: 12, height: 1.25);

  final _controller = ScrollController();
  late Terminal _terminal;
  List<ConsoleLine> _renderedLines = const <ConsoleLine>[];

  @override
  void initState() {
    super.initState();
    _terminal = _createTerminal();
    _syncTerminal();
  }

  @override
  void didUpdateWidget(covariant ConsoleLogView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTerminal();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return Container(
      height: 350,
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border.all(color: colors.border),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'CONSOLE LOGS',
                    style: theme.textTheme.small.copyWith(
                      color: colors.mutedForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${widget.lines.length}/$_maxLines',
                  style: theme.textTheme.small.copyWith(
                    color: colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.lines.isEmpty
                ? Center(
                    key: const Key('console-log-empty'),
                    child: Text(
                      'Waiting for logs...',
                      style: theme.textTheme.muted.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  )
                : TerminalView(
                    _terminal,
                    key: const Key('console-log-terminal'),
                    scrollController: _controller,
                    autoResize: true,
                    readOnly: true,
                    theme: _terminalTheme,
                    textStyle: _terminalStyle,
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  ),
          ),
        ],
      ),
    );
  }

  Terminal _createTerminal() {
    return Terminal(maxLines: _maxLines);
  }

  void _syncTerminal() {
    final lines = widget.lines;

    if (lines.isEmpty) {
      if (_renderedLines.isNotEmpty) {
        _terminal = _createTerminal();
        _renderedLines = const <ConsoleLine>[];
      }
      return;
    }

    final overlap = _overlapCount(_renderedLines, lines);
    if (_renderedLines.isNotEmpty && overlap == 0) {
      _terminal = _createTerminal();
    }

    final start = _renderedLines.isNotEmpty && overlap == 0 ? 0 : overlap;
    for (var index = start; index < lines.length; index++) {
      _terminal.write(lines[index].terminalText);
    }

    _renderedLines = List<ConsoleLine>.of(lines, growable: false);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  int _overlapCount(List<ConsoleLine> oldLines, List<ConsoleLine> newLines) {
    final maxOverlap = oldLines.length < newLines.length
        ? oldLines.length
        : newLines.length;
    for (var candidate = maxOverlap; candidate > 0; candidate--) {
      var matches = true;
      final oldStart = oldLines.length - candidate;
      for (var index = 0; index < candidate; index++) {
        if (!identical(oldLines[oldStart + index], newLines[index])) {
          matches = false;
          break;
        }
      }
      if (matches) return candidate;
    }
    return 0;
  }

  void _scrollToBottom() {
    if (!_controller.hasClients) return;
    _controller.jumpTo(_controller.position.maxScrollExtent);
  }
}
