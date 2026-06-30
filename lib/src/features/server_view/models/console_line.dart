import 'dart:convert';

enum AnsiConsoleColor {
  black,
  red,
  green,
  yellow,
  blue,
  magenta,
  cyan,
  white,
  brightBlack,
  brightRed,
  brightGreen,
  brightYellow,
  brightBlue,
  brightMagenta,
  brightCyan,
  brightWhite,
}

class ConsoleTextSegment {
  const ConsoleTextSegment({required this.text, this.color});

  final String text;
  final AnsiConsoleColor? color;
}

class ConsoleLine {
  const ConsoleLine({
    required this.raw,
    required this.terminalText,
    required this.segments,
    required this.timestamp,
    this.source = ConsoleLineSource.console,
  });

  final String raw;
  final String terminalText;
  final List<ConsoleTextSegment> segments;
  final DateTime timestamp;
  final ConsoleLineSource source;

  factory ConsoleLine.parseAnsi(
    String raw, {
    DateTime? timestamp,
    ConsoleLineSource source = ConsoleLineSource.console,
  }) {
    final terminalText = normalizeTerminalText(raw);
    final segments = <ConsoleTextSegment>[];
    final matches = _ansiPattern.allMatches(terminalText).toList(
      growable: false,
    );
    var cursor = 0;
    AnsiConsoleColor? currentColor;

    for (final match in matches) {
      if (match.start > cursor) {
        segments.add(
          ConsoleTextSegment(
            text: _plainTerminalText(
              terminalText.substring(cursor, match.start),
            ),
            color: currentColor,
          ),
        );
      }

      currentColor = _applyCodes(match.group(1) ?? '', currentColor);
      cursor = match.end;
    }

    if (cursor < terminalText.length) {
      segments.add(
        ConsoleTextSegment(
          text: _plainTerminalText(terminalText.substring(cursor)),
          color: currentColor,
        ),
      );
    }

    return ConsoleLine(
      raw: raw,
      terminalText: terminalText,
      segments: segments,
      timestamp: timestamp ?? DateTime.now(),
      source: source,
    );
  }

  String get plainText => _plainTerminalText(terminalText);

  static String normalizeTerminalText(String raw) {
    return _stripUnsupportedControls(_repairMojibake(raw));
  }

  static final RegExp _ansiPattern = RegExp(r'\x1B\[([0-9;]*)m');
  static final RegExp _mojibakeTokenPattern = RegExp(
    r'[^\s]*[\u00c3\u00c2\u00e2][^\s]*',
  );

  static AnsiConsoleColor? _applyCodes(
    String rawCodes,
    AnsiConsoleColor? currentColor,
  ) {
    final codes = rawCodes.isEmpty
        ? const <int>[0]
        : rawCodes
              .split(';')
              .map((code) => int.tryParse(code))
              .whereType<int>();

    var color = currentColor;
    for (final code in codes) {
      if (code == 0) {
        color = null;
      } else {
        color = _colorForCode(code) ?? color;
      }
    }
    return color;
  }

  static AnsiConsoleColor? _colorForCode(int code) {
    return switch (code) {
      30 => AnsiConsoleColor.black,
      31 => AnsiConsoleColor.red,
      32 => AnsiConsoleColor.green,
      33 => AnsiConsoleColor.yellow,
      34 => AnsiConsoleColor.blue,
      35 => AnsiConsoleColor.magenta,
      36 => AnsiConsoleColor.cyan,
      37 => AnsiConsoleColor.white,
      90 => AnsiConsoleColor.brightBlack,
      91 => AnsiConsoleColor.brightRed,
      92 => AnsiConsoleColor.brightGreen,
      93 => AnsiConsoleColor.brightYellow,
      94 => AnsiConsoleColor.brightBlue,
      95 => AnsiConsoleColor.brightMagenta,
      96 => AnsiConsoleColor.brightCyan,
      97 => AnsiConsoleColor.brightWhite,
      _ => null,
    };
  }

  static String _repairMojibake(String text) {
    final withCommonPunctuation = _commonMojibakeReplacements.entries.fold(
      text,
      (value, replacement) => value.replaceAll(
        replacement.key,
        replacement.value,
      ),
    );

    return withCommonPunctuation.replaceAllMapped(_mojibakeTokenPattern, (
      match,
    ) {
      final token = match.group(0)!;
      try {
        final repaired = utf8.decode(latin1.encode(token));
        if (_isConservativeRepair(token, repaired)) return repaired;
      } on Object {
        return token;
      }
      return token;
    });
  }

  static bool _isConservativeRepair(String original, String repaired) {
    if (original == repaired || repaired.contains('\uFFFD')) return false;
    final originalMarkers = _mojibakeMarkerCount(original);
    final repairedMarkers = _mojibakeMarkerCount(repaired);
    return originalMarkers > 0 && repairedMarkers < originalMarkers;
  }

  static int _mojibakeMarkerCount(String text) {
    var count = 0;
    for (final codeUnit in text.codeUnits) {
      if (codeUnit == 0x00c3 || codeUnit == 0x00c2 || codeUnit == 0x00e2) {
        count++;
      }
    }
    return count;
  }

  static String _stripUnsupportedControls(String text) {
    final buffer = StringBuffer();
    for (var index = 0; index < text.length; index++) {
      final codeUnit = text.codeUnitAt(index);
      final allowedControl =
          codeUnit == 0x0007 ||
          codeUnit == 0x0008 ||
          codeUnit == 0x0009 ||
          codeUnit == 0x000a ||
          codeUnit == 0x000d ||
          codeUnit == 0x001b;
      if ((codeUnit < 0x0020 && !allowedControl) || codeUnit == 0x007f) {
        continue;
      }
      buffer.writeCharCode(codeUnit);
    }
    return buffer.toString();
  }

  static String _plainTerminalText(String text) {
    final lines = <String>[];
    var line = <String>[];
    var cursor = 0;

    void writeText(String value) {
      if (cursor >= line.length) {
        while (cursor > line.length) {
          line.add(' ');
        }
        line.add(value);
      } else {
        line[cursor] = value;
      }
      cursor++;
    }

    void eraseInLine(int mode) {
      if (mode == 1) {
        for (var index = 0; index <= cursor && index < line.length; index++) {
          line[index] = ' ';
        }
        return;
      }
      if (mode == 2) {
        line = <String>[];
        cursor = 0;
        return;
      }
      if (cursor < line.length) {
        line.removeRange(cursor, line.length);
      }
    }

    for (var index = 0; index < text.length;) {
      final codeUnit = text.codeUnitAt(index);
      if (codeUnit == 0x001b) {
        index = _consumeEscapeSequence(text, index, eraseInLine);
        continue;
      }
      if (codeUnit == 0x000d) {
        cursor = 0;
        index++;
        continue;
      }
      if (codeUnit == 0x000a) {
        lines.add(line.join().trimRight());
        line = <String>[];
        cursor = 0;
        index++;
        continue;
      }
      if (codeUnit == 0x0008) {
        if (cursor > 0) cursor--;
        index++;
        continue;
      }
      if (codeUnit == 0x0009) {
        final spaces = 4 - (cursor % 4);
        for (var count = 0; count < spaces; count++) {
          writeText(' ');
        }
        index++;
        continue;
      }
      if (codeUnit >= 0x0020) {
        final nextIndex = index + (codeUnit >= 0xd800 && codeUnit <= 0xdbff
            ? 2
            : 1);
        writeText(text.substring(index, nextIndex));
        index = nextIndex;
        continue;
      }
      index++;
    }

    if (line.isNotEmpty || lines.isEmpty) {
      lines.add(line.join().trimRight());
    }
    return lines.join('\n');
  }

  static int _consumeEscapeSequence(
    String text,
    int escapeIndex,
    void Function(int mode) eraseInLine,
  ) {
    var index = escapeIndex + 1;
    if (index >= text.length) return index;

    final introducer = text.codeUnitAt(index);
    if (introducer == 0x005b) {
      index++;
      final parameterStart = index;
      while (index < text.length) {
        final codeUnit = text.codeUnitAt(index);
        if (codeUnit >= 0x0040 && codeUnit <= 0x007e) {
          if (codeUnit == 0x004b) {
            final rawMode = text.substring(parameterStart, index).split(';');
            eraseInLine(int.tryParse(rawMode.first) ?? 0);
          }
          return index + 1;
        }
        index++;
      }
      return index;
    }

    if (introducer == 0x005d) {
      index++;
      while (index < text.length) {
        final codeUnit = text.codeUnitAt(index);
        if (codeUnit == 0x0007) return index + 1;
        if (codeUnit == 0x001b &&
            index + 1 < text.length &&
            text.codeUnitAt(index + 1) == 0x005c) {
          return index + 2;
        }
        index++;
      }
      return index;
    }

    return index + 1;
  }

  static const Map<String, String> _commonMojibakeReplacements =
      <String, String>{
        '\u00c2\u00a0': ' ',
        '\u00c2': '',
        '\u00e2\u0080\u0098': '\u2018',
        '\u00e2\u0080\u0099': '\u2019',
        '\u00e2\u0080\u009c': '\u201c',
        '\u00e2\u0080\u009d': '\u201d',
        '\u00e2\u0080\u0093': '\u2013',
        '\u00e2\u0080\u0094': '\u2014',
        '\u00e2\u0080\u00a6': '\u2026',
        '\u00e2\u0082\u00ac': '\u20ac',
        '\u00e2\u20ac\u02dc': '\u2018',
        '\u00e2\u20ac\u2122': '\u2019',
        '\u00e2\u20ac\u0153': '\u201c',
        '\u00e2\u20ac\ufffd': '\u201d',
        '\u00e2\u20ac\u201c': '\u2013',
        '\u00e2\u20ac\u201d': '\u2014',
        '\u00e2\u20ac\u00a6': '\u2026',
      };
}

enum ConsoleLineSource { console, daemon, error }

class ConsoleLogBuffer {
  ConsoleLogBuffer({this.maxLines = 5000});

  final int maxLines;
  final List<ConsoleLine> _lines = <ConsoleLine>[];

  List<ConsoleLine> get lines => List<ConsoleLine>.unmodifiable(_lines);

  void add(ConsoleLine line) {
    _lines.add(line);
    _trim();
  }

  void addAll(Iterable<ConsoleLine> lines) {
    _lines.addAll(lines);
    _trim();
  }

  void clear() {
    _lines.clear();
  }

  void _trim() {
    final overflow = _lines.length - maxLines;
    if (overflow > 0) _lines.removeRange(0, overflow);
  }
}
