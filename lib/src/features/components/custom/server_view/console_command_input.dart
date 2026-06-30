import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ConsoleCommandInput extends StatefulWidget {
  const ConsoleCommandInput({
    super.key,
    required this.onSubmitted,
    this.enabled = true,
  });

  final Future<bool> Function(String command) onSubmitted;
  final bool enabled;

  @override
  State<ConsoleCommandInput> createState() => _ConsoleCommandInputState();
}

class _ConsoleCommandInputState extends State<ConsoleCommandInput> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      decoration: BoxDecoration(
        color: colors.secondary.withValues(alpha: .45),
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.terminal, size: 16, color: colors.mutedForeground),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: widget.enabled && !_sending,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.send,
              style: TextStyle(color: colors.foreground),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Type a command...',
                hintStyle: TextStyle(color: colors.mutedForeground),
              ),
              onSubmitted: (_) => _submit(),
            ),
          ),
          Tooltip(
            message: 'Send command',
            child: IconButton(
              onPressed: widget.enabled && !_sending ? _submit : null,
              icon: _sending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined),
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final command = _controller.text.trim();
    if (command.isEmpty || _sending) return;

    setState(() => _sending = true);
    try {
      final sent = await widget.onSubmitted(command);
      if (sent) _controller.clear();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }
}
