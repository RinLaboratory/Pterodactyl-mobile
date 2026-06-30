import 'package:flutter_test/flutter_test.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/console_line.dart';
import 'package:pterodactyl_mobile/src/features/server_view/models/server_runtime_sample.dart';
import 'package:pterodactyl_mobile/src/pterodactyl/models/server_file_object.dart';

void main() {
  group('console ANSI parser', () {
    test('keeps text and maps bright red reset sequences', () {
      final line = ConsoleLine.parseAnsi(
        '\u001b[91mTiempo de destierro restante: 30m\u001b[0m',
      );

      expect(line.plainText, 'Tiempo de destierro restante: 30m');
      expect(line.segments, hasLength(1));
      expect(line.segments.first.color, AnsiConsoleColor.brightRed);
    });

    test('ignores unknown codes without dropping text', () {
      final line = ConsoleLine.parseAnsi('ok \u001b[999mstill ok');

      expect(line.plainText, 'ok still ok');
      expect(line.segments.last.color, isNull);
    });

    test('normalizes carriage-return clear-line console output', () {
      final line = ConsoleLine.parseAnsi(
        '>....\r\u001b[K[21:18:14 INFO]: [connected player] '
        'GABRIEL0U (/200.106.93.173:52421) has disconnected: '
        '\u001b[91mSu direcciÃ³n IP ha sido bloqueada por presunta '
        'invasiÃ³n.\u001b[0m',
      );

      expect(line.terminalText, contains('\u001b[K'));
      expect(line.terminalText, contains('\u001b[91m'));
      expect(line.plainText, isNot(contains('>....')));
      expect(line.plainText, isNot(contains('\u001b')));
      expect(line.plainText, isNot(contains('Ã')));
      expect(line.plainText, contains('Su dirección IP'));
      expect(line.plainText, contains('presunta invasión.'));
    });

    test('repairs mojibake conservatively', () {
      final mojibake = ConsoleLine.parseAnsi(
        'Su direcciÃ³n IP ha sido bloqueada por invasiÃ³n.',
      );
      final correct = ConsoleLine.parseAnsi(
        'Su dirección IP ha sido bloqueada por invasión.',
      );

      expect(
        mojibake.plainText,
        'Su dirección IP ha sido bloqueada por invasión.',
      );
      expect(
        correct.plainText,
        'Su dirección IP ha sido bloqueada por invasión.',
      );
    });

    test('maps standard and bright ANSI foreground colors', () {
      const expectedColors = <int, AnsiConsoleColor>{
        30: AnsiConsoleColor.black,
        31: AnsiConsoleColor.red,
        32: AnsiConsoleColor.green,
        33: AnsiConsoleColor.yellow,
        34: AnsiConsoleColor.blue,
        35: AnsiConsoleColor.magenta,
        36: AnsiConsoleColor.cyan,
        37: AnsiConsoleColor.white,
        90: AnsiConsoleColor.brightBlack,
        91: AnsiConsoleColor.brightRed,
        92: AnsiConsoleColor.brightGreen,
        93: AnsiConsoleColor.brightYellow,
        94: AnsiConsoleColor.brightBlue,
        95: AnsiConsoleColor.brightMagenta,
        96: AnsiConsoleColor.brightCyan,
        97: AnsiConsoleColor.brightWhite,
      };

      for (final entry in expectedColors.entries) {
        final line = ConsoleLine.parseAnsi(
          '\u001b[${entry.key}mcolor\u001b[0m',
        );
        expect(line.segments.single.color, entry.value, reason: '${entry.key}');
      }
    });

    test('keeps multiple output lines as a single terminal chunk', () {
      final line = ConsoleLine.parseAnsi('first\r\nsecond\r\n');

      expect(line.terminalText, 'first\r\nsecond\r\n');
      expect(line.plainText, 'first\nsecond');
    });

    test('trims console buffer to max lines', () {
      final buffer = ConsoleLogBuffer(maxLines: 3);

      for (var index = 0; index < 5; index++) {
        buffer.add(ConsoleLine.parseAnsi('line-$index'));
      }

      expect(buffer.lines.map((line) => line.plainText), <String>[
        'line-2',
        'line-3',
        'line-4',
      ]);
    });
  });

  group('server files', () {
    test('parses file object and archive suffixes', () {
      final file = ServerFileObject.fromJson(<String, Object?>{
        'name': 'backup.tar.gz',
        'mode': '-rw-r--r--',
        'mode_bits': '644',
        'size': 1024,
        'is_file': true,
        'is_symlink': false,
        'mimetype': 'application/gzip',
        'created_at': '2026-06-29T12:00:00Z',
        'modified_at': '2026-06-29T12:02:00Z',
      });

      expect(file.name, 'backup.tar.gz');
      expect(file.modeBits, 644);
      expect(file.isFile, isTrue);
      expect(file.isDirectory, isFalse);
      expect(file.isArchive, isTrue);
      expect(file.createdAt, DateTime.parse('2026-06-29T12:00:00Z'));
    });

    test('detects supported archive extensions', () {
      const names = <String>[
        'world.rar',
        'world.tar',
        'world.gz',
        'world.tar.gz',
        'world.zip',
        'world.7z',
        'world.bz2',
        'world.xz',
      ];

      for (final name in names) {
        final file = ServerFileObject.fromJson(<String, Object?>{
          'name': name,
          'is_file': true,
        });
        expect(file.isArchive, isTrue, reason: name);
      }
    });
  });

  group('runtime stats', () {
    test('parses websocket stats and computes network rate by delta', () {
      final first = ServerRuntimeSample.fromStatsPayload(
        '{"state":"running","memory_bytes":1024,"cpu_absolute":10,'
        '"disk_bytes":2048,"network":{"rx_bytes":1000,"tx_bytes":500},'
        '"uptime":100}',
        timestamp: DateTime.utc(2026, 6, 29, 12),
      );
      final second = ServerRuntimeSample.fromStatsPayload(
        '{"state":"running","memory_bytes":2048,"cpu_absolute":20,'
        '"disk_bytes":4096,"network":{"rx_bytes":2500,"tx_bytes":900},'
        '"uptime":200}',
        previous: first,
        timestamp: DateTime.utc(2026, 6, 29, 12, 0, 3),
      );

      expect(second.resources.memoryBytes, 2048);
      expect(second.resources.cpuAbsolute, 20);
      expect(second.networkRxRateBytes, 500);
      expect(second.networkTxRateBytes, closeTo(133.33, .01));
    });
  });
}
