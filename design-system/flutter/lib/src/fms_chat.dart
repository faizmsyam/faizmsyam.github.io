import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu pesan di [FmsChat].
@immutable
class FmsMessage {
  const FmsMessage(
    this.text, {
    this.name = '',
    this.time = '',
    this.mine = false,
  });

  final String text;
  final String name;
  final String time;

  /// Dikirim oleh pengguna sendiri.
  final bool mine;
}

/// Percakapan dengan gelembung yang menyatu per orang.
class FmsChat extends StatefulWidget {
  const FmsChat({
    super.key,
    required this.messages,
    required this.onSend,
    this.title,
    this.typing,
    this.height = 380,
    this.radius,
  });

  /// Yang paling lama di depan.
  final List<FmsMessage> messages;
  final ValueChanged<String> onSend;
  final String? title;

  /// Nama yang sedang mengetik, atau null.
  final String? typing;
  final double height;
  final double? radius;

  @override
  State<FmsChat> createState() => _FmsChatState();
}

class _FmsChatState extends State<FmsChat> with SingleTickerProviderStateMixin {
  FmsTokens get _fms => FmsTokens.of(context);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();
  late final AnimationController _dots = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    if (widget.typing != null) _dots.repeat();
  }

  @override
  void didUpdateWidget(FmsChat old) {
    super.didUpdateWidget(old);
    if (widget.typing == null) {
      _dots.stop();
    } else if (!_dots.isAnimating) {
      _dots.repeat();
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    _dots.dispose();
    super.dispose();
  }

  void _send() {
    final String text = _text.text.trim();
    _focus.requestFocus();
    if (text.isEmpty) return;
    _text.clear();
    widget.onSend(text);
    if (_scroll.hasClients) {
      _scroll.animateTo(0, duration: _fms.time(300), curve: Curves.easeOut);
    }
  }

  Widget _bubble(Widget child, {required bool mine, required bool last}) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final Radius round = Radius.circular(
      _fms.by(_fms.boxRadius.clamp(0, 18), 8),
    );
    final Radius corner = Radius.circular(_fms.by(5, 3));
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: _fms.lively ? 0.5 : 0.98, end: 1),
      duration: _fms.duration,
      curve: _fms.spring,
      builder: (BuildContext context, double t, Widget? child) =>
          Transform.scale(
            scale: t,
            alignment: mine ? Alignment.bottomRight : Alignment.bottomLeft,
            child: child,
          ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: _fms.by(14, 11),
          vertical: _fms.by(9, 7),
        ),
        decoration: BoxDecoration(
          color: mine ? c.primary : c.surfaceContainerHighest,
          borderRadius: BorderRadius.only(
            topLeft: round,
            topRight: round,
            bottomLeft: mine ? round : corner,
            bottomRight: mine ? corner : round,
          ),
        ),
        child: child,
      ),
    );
  }

  Widget _message(int i) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<FmsMessage> all = widget.messages;
    final FmsMessage m = all[i];
    String who(FmsMessage m) => m.mine ? '' : m.name;
    final bool first = i == 0 || who(all[i - 1]) != who(m);
    final bool last = i == all.length - 1 || who(all[i + 1]) != who(m);
    final TextStyle small = TextStyle(
      color: c.onSurfaceVariant,
      fontSize: _fms.text - 4,
    );
    return Align(
      key: ObjectKey(m),
      alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.84,
        alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(top: first ? 9 : 3),
          child: Column(
            crossAxisAlignment: m.mine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (first && !m.mine && m.name.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 3),
                  child: Text(
                    m.name,
                    style: small.copyWith(
                      fontSize: _fms.text - 3,
                      fontWeight: _fms.semi,
                    ),
                  ),
                ),
              _bubble(
                Text(
                  m.text,
                  style: TextStyle(
                    color: m.mine ? c.onPrimary : c.onSurface,
                    fontSize: _fms.by(_fms.text, _fms.text - 1),
                    height: 1.4,
                  ),
                ),
                mine: m.mine,
                last: last,
              ),
              if (last && m.time.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 3, 4, 0),
                  child: Text(m.time, style: small),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typing() {
    final ColorScheme c = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      label: '${widget.typing} ${_fms.say('sedang mengetik', 'is typing')}',
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(top: 9),
          child: _bubble(
            AnimatedBuilder(
              animation: _dots,
              builder: (BuildContext context, Widget? child) => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  for (int i = 0; i < 3; i++)
                    Builder(
                      builder: (BuildContext context) {
                        final double t = (_dots.value - i * 0.14) % 1;
                        final double up = t < 0.6 ? 1 - (t / 0.3 - 1).abs() : 0;
                        return Transform.translate(
                          offset: Offset(0, _fms.by(-5, 0) * up),
                          child: Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: c.onSurfaceVariant.withValues(
                                alpha: 0.5 + 0.5 * up,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
            mine: false,
            last: true,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final BorderSide line = BorderSide(
      color: c.outlineVariant,
      width: _fms.line,
    );
    final int extra = widget.typing == null ? 0 : 1;
    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          widget.radius ?? _fms.by(_fms.boxRadius, _fms.radius + 2),
        ),
        side: line,
      ),
      child: SizedBox(
        height: widget.height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.title != null)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: _fms.by(18, 14),
                  vertical: _fms.by(12, 10),
                ),
                decoration: BoxDecoration(border: Border(bottom: line)),
                child: Text(
                  widget.title!,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: _fms.text,
                    fontWeight: _fms.by(_fms.heavy, _fms.semi),
                  ),
                ),
              ),
            Expanded(
              // Reversed, so new messages appear at the bottom without a jump.
              child: ListView.builder(
                controller: _scroll,
                reverse: true,
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                itemCount: widget.messages.length + extra,
                itemBuilder: (BuildContext context, int i) => i < extra
                    ? _typing()
                    : _message(widget.messages.length - 1 - (i - extra)),
              ),
            ),
            Container(
              padding: EdgeInsets.all(_fms.by(10, 8)),
              decoration: BoxDecoration(border: Border(top: line)),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: FmsFieldBox(
                      minHeight: _fms.buttonHeight - 2,
                      active: _focus.hasFocus,
                      child: FmsPlainInput(
                        controller: _text,
                        focusNode: _focus,
                        label: _fms.say('Tulis pesan', 'Write a message'),
                        hint: _fms.say('Tulis pesan', 'Write a message'),
                        onSubmitted: _send,
                      ),
                    ),
                  ),
                  FmsIconTap(
                    Icons.arrow_upward_rounded,
                    filled: true,
                    size: _fms.buttonHeight - 2,
                    label: _fms.say('Kirim', 'Send'),
                    onTap: _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
