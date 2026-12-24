import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu kejadian di [FmsProfileScreen].
@immutable
class FmsProfileEvent {
  const FmsProfileEvent(this.title, this.time, [this.note]);

  final String title;
  final String time;
  final String? note;
}

/// Profil dengan foto, angka, kegiatan, dan data diri.
///
/// Di layar sempit sampulnya melipat jadi bar saat digulir. Mulai 720 px
/// isinya dua kolom.
class FmsProfileScreen extends StatefulWidget {
  const FmsProfileScreen({
    super.key,
    required this.name,
    required this.role,
    this.photo,
    this.onPhoto,
    this.stats = const {},
    this.activity = const {},
    this.info = const {},
    this.onSave,
    this.onDuty = true,
    this.onDutyChanged,
  });

  final String name;
  final String role;
  final ImageProvider? photo;

  /// Dipanggil saat fotonya disentuh.
  final VoidCallback? onPhoto;

  /// Angka singkat: label ke nilai.
  final Map<String, String> stats;

  /// Kegiatan per hari.
  final Map<String, List<FmsProfileEvent>> activity;

  /// Data diri: label ke isi.
  final Map<String, String> info;

  /// Kalau future-nya gagal, isiannya tetap terbuka.
  final Future<void> Function(String name, String role)? onSave;
  final bool onDuty;
  final ValueChanged<bool>? onDutyChanged;

  @override
  State<FmsProfileScreen> createState() => _FmsProfileScreenState();
}

class _FmsProfileScreenState extends State<FmsProfileScreen> {
  final ScrollController _scroll = ScrollController();
  late final TextEditingController _nameField = TextEditingController();
  late final TextEditingController _roleField = TextEditingController();
  late String _name = widget.name;
  late String _role = widget.role;
  late bool _duty = widget.onDuty;
  final List<FmsProfileEvent> _fresh = [];
  int _tab = 0;
  bool _edit = false;
  bool _busy = false;
  bool _tried = false;
  bool _failed = false;

  @override
  void dispose() {
    _scroll.dispose();
    _nameField.dispose();
    _roleField.dispose();
    super.dispose();
  }

  void _start() {
    _nameField.text = _name;
    _roleField.text = _role;
    setState(() {
      _edit = true;
      _tried = false;
      _failed = false;
    });
  }

  Future<void> _save() async {
    final String name = _nameField.text.trim();
    final String role = _roleField.text.trim();
    setState(() {
      _tried = true;
      _failed = false;
    });
    if (name.isEmpty || role.isEmpty || _busy) return;
    setState(() => _busy = true);
    bool ok = true;
    try {
      await widget.onSave?.call(name, role);
    } on Object {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = !ok;
      if (!ok) return;
      _name = name;
      _role = role;
      _edit = false;
    });
  }

  void _toggleDuty() {
    final FmsTokens fms = FmsTokens.of(context);
    final String now = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.now(), alwaysUse24HourFormat: true);
    setState(() {
      _duty = !_duty;
      // What just happened also lands in the list of today.
      _fresh.insert(
        0,
        FmsProfileEvent(
          _duty
              ? fms.say('Kembali bertugas', 'Back on duty')
              : fms.say('Mulai istirahat', 'Took a break'),
          fms.say(now.replaceAll(':', '.'), now),
        ),
      );
    });
    widget.onDutyChanged?.call(_duty);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    return ColoredBox(
      color: c.surface,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) => Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: box.maxWidth,
              child: box.maxWidth >= 720 ? _wide(context) : _narrow(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _wide(BuildContext context) => SingleChildScrollView(
    child: Stack(
      children: [
        SizedBox(height: 150, width: double.infinity, child: _cover(context)),
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 94, 32, 48),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 44,
            children: [
              SizedBox(
                width: 304,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _face(context, 112),
                    const SizedBox(height: 14),
                    _identity(context),
                    _stats(context),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 68),
                  child: _more(context),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// The cover and the photo shrink with the first bit of scrolling.
  Widget _narrow(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 188, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _identity(context),
                _stats(context),
                const SizedBox(height: 22),
                _more(context),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _scroll,
            builder: (BuildContext context, Widget? _) {
              final double y = _scroll.hasClients ? _scroll.offset : 0;
              final double at = (y / 74).clamp(0, 1);
              return Stack(
                children: [
                  Positioned(
                    top: -y.clamp(0, 72).toDouble(),
                    left: 0,
                    right: 0,
                    height: 128 + math.max(0, -y),
                    child: IgnorePointer(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _cover(context),
                          Opacity(
                            opacity: at,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: c.surface,
                                border: Border(
                                  bottom: BorderSide(color: c.outlineVariant),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 68,
                            right: 16,
                            bottom: 16,
                            child: Opacity(
                              opacity: (at * 5 - 4).clamp(0, 1),
                              child: ExcludeSemantics(
                                child: Text(
                                  _name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: c.onSurface,
                                    fontSize: fms.text,
                                    height: 1.5,
                                    fontWeight: fms.by(fms.heavy, fms.semi),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: math.max(82 - y, 8),
                    left: 16,
                    child: Transform.scale(
                      scale: 1 - 0.565 * at,
                      alignment: Alignment.topLeft,
                      child: _face(context, 92),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _cover(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return fms.corporate
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: c.surfaceContainerHighest,
              border: Border(bottom: BorderSide(color: c.outlineVariant)),
            ),
          )
        : ColoredBox(
            color: c.surface,
            child: CustomPaint(painter: _FmsClothPainter(c.primary)),
          );
  }

  Widget _face(BuildContext context, double size) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final BorderRadius round = BorderRadius.circular(
      fms.by(fms.buttonRadius * 1.7, size),
    );
    final double light = fms.by(26, 20);
    return Semantics(
      button: widget.onPhoto != null,
      label: widget.onPhoto == null
          ? null
          : fms.say('Ganti foto', 'Change photo'),
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: round,
                  boxShadow: [BoxShadow(color: c.surface, spreadRadius: 5)],
                ),
                child: Material(
                  color: fms.by(c.onSurface, c.primaryContainer),
                  borderRadius: round,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: widget.onPhoto,
                    child: widget.photo == null
                        ? Center(
                            child: ExcludeSemantics(
                              child: Text(
                                _name
                                    .split(' ')
                                    .where((String w) => w.isNotEmpty)
                                    .map((String w) => w[0])
                                    .take(2)
                                    .join()
                                    .toUpperCase(),
                                style: TextStyle(
                                  color: fms.by(
                                    c.surface,
                                    c.onPrimaryContainer,
                                  ),
                                  fontSize: size * fms.by(0.35, 0.3),
                                  fontWeight: fms.by(fms.heavy, fms.semi),
                                ),
                              ),
                            ),
                          )
                        : Ink.image(image: widget.photo!, fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
            // On duty: a green light. On a break: a cup of coffee.
            Positioned(
              right: fms.by(-8, 0),
              bottom: fms.by(-8, 0),
              child: AnimatedContainer(
                duration: fms.time(250),
                width: light,
                height: light,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (_duty ? FmsTone.ok : FmsTone.warn).of(c),
                  boxShadow: [BoxShadow(color: c.surface, spreadRadius: 4)],
                ),
                child: AnimatedScale(
                  scale: _duty ? 0 : 1,
                  duration: fms.time(420),
                  curve: fms.spring,
                  child: Icon(
                    Icons.local_cafe_rounded,
                    size: light * 0.62,
                    color: c.surface,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _identity(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final ButtonStyle quiet = FilledButton.styleFrom(
      backgroundColor: fms.by(c.surfaceContainerHighest, c.surface),
      foregroundColor: c.onSurface,
      side: fms.corporate ? BorderSide(color: c.outlineVariant) : null,
    );
    String? need(TextEditingController field, String label) =>
        _tried && field.text.trim().isEmpty
        ? '$label ${fms.say('wajib diisi', 'is required')}'
        : null;
    return AnimatedSize(
      duration: fms.time(220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_edit) ...[
            Semantics(
              header: true,
              child: Text(
                _name,
                style: TextStyle(
                  color: c.onSurface,
                  fontSize: fms.text * fms.by(1.6, 1.35),
                  height: 1.25,
                  letterSpacing: fms.by(-0.4, -0.2),
                  fontWeight: fms.by(fms.heavy, fms.semi),
                ),
              ),
            ),
            Text(
              _role,
              style: TextStyle(
                color: c.onSurfaceVariant,
                fontSize: fms.by(fms.text, fms.text - 1),
                height: 1.5,
              ),
            ),
          ] else ...[
            for (final (TextEditingController field, String label) in [
              (_nameField, fms.say('Nama', 'Name')),
              (_roleField, fms.say('Peran', 'Role')),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FmsFieldBox(
                  error: need(field, label),
                  child: FmsPlainInput(
                    controller: field,
                    label: label,
                    autofocus: field == _nameField,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: _save,
                  ),
                ),
              ),
            if (_failed)
              Semantics(
                liveRegion: true,
                child: Text(
                  fms.say(
                    'Belum tersimpan. Coba lagi.',
                    'Not saved yet. Try again.',
                  ),
                  style: TextStyle(color: c.error, fontSize: fms.text - 1),
                ),
              ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _edit
                ? [
                    FilledButton(
                      onPressed: _busy ? null : _save,
                      child: Text(
                        _busy
                            ? fms.say('Menyimpan…', 'Saving…')
                            : fms.say('Simpan', 'Save'),
                      ),
                    ),
                    FilledButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() => _edit = false),
                      style: quiet,
                      child: Text(fms.say('Batal', 'Cancel')),
                    ),
                  ]
                : [
                    FilledButton(
                      onPressed: _start,
                      child: Text(fms.say('Ubah profil', 'Edit profile')),
                    ),
                    FilledButton(
                      onPressed: _toggleDuty,
                      style: quiet,
                      child: Text(
                        _duty
                            ? fms.say('Sedang bertugas', 'On duty')
                            : fms.say('Istirahat', 'On a break'),
                      ),
                    ),
                  ],
          ),
        ],
      ),
    );
  }

  Widget _stats(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (int i, MapEntry<String, String> s)
                in widget.stats.entries.indexed)
              Expanded(
                child: Container(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : 14, right: 10),
                  decoration: BoxDecoration(
                    border: i == 0
                        ? null
                        : Border(left: BorderSide(color: c.outlineVariant)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.value,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: fms.text * fms.by(1.5, 1.25),
                          height: 1.25,
                          fontWeight: fms.by(fms.heavy, fms.semi),
                        ),
                      ),
                      Text(
                        s.key,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: fms.text - 2,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _more(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.outlineVariant)),
          ),
          child: Row(
            spacing: 22,
            children: [
              for (final (int i, String label) in [
                fms.say('Kegiatan', 'Activity'),
                fms.say('Data diri', 'Details'),
              ].indexed)
                Semantics(
                  button: true,
                  selected: _tab == i,
                  inMutuallyExclusiveGroup: true,
                  child: InkWell(
                    onTap: () => setState(() => _tab = i),
                    child: Container(
                      height: fms.buttonHeight,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            width: fms.by(3, 2),
                            color: _tab == i
                                ? c.onPrimaryContainer
                                : Colors.transparent,
                          ),
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: _tab == i ? c.onSurface : c.onSurfaceVariant,
                          fontSize: fms.by(fms.text, fms.text - 1),
                          fontWeight: fms.by(
                            fms.bold,
                            _tab == i ? fms.semi : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        AnimatedSwitcher(
          duration: fms.time(240),
          switchInCurve: Curves.easeOutCubic,
          layoutBuilder: (Widget? now, List<Widget> _) =>
              now ?? const SizedBox.shrink(),
          child: KeyedSubtree(
            key: ValueKey<int>(_tab),
            child: _tab == 0 ? _activity(context) : _info(context),
          ),
        ),
      ],
    );
  }

  Widget _activity(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle soft = TextStyle(
      color: c.onSurfaceVariant,
      fontSize: fms.text - 1,
      height: 1.5,
    );
    final double dot = fms.by(12, 8);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (int d, MapEntry<String, List<FmsProfileEvent>> day)
            in widget.activity.entries.indexed) ...[
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 10),
            child: Semantics(
              header: true,
              child: Text(
                day.key,
                style: soft.copyWith(
                  fontSize: fms.text - 2,
                  fontWeight: fms.semi,
                ),
              ),
            ),
          ),
          for (final (int i, FmsProfileEvent e) in [
            if (d == 0) ..._fresh,
            ...day.value,
          ].indexed)
            TweenAnimationBuilder<double>(
              key: ValueKey<String>('$d ${e.title} ${e.time}'),
              tween: Tween<double>(
                begin: d == 0 && i < _fresh.length ? 0 : 1,
                end: 1,
              ),
              duration: fms.time(420),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double t, Widget? child) =>
                  ClipRect(
                    clipBehavior: t < 1 ? Clip.hardEdge : Clip.none,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      heightFactor: t,
                      child: Opacity(opacity: t, child: child),
                    ),
                  ),
              child: Stack(
                children: [
                  if (i < day.value.length + (d == 0 ? _fresh.length : 0) - 1)
                    Positioned(
                      left: dot / 2 - fms.by(1, 0.5),
                      top: 18,
                      bottom: 0,
                      width: fms.by(2, 1),
                      child: ColoredBox(color: c.outlineVariant),
                    ),
                  Positioned(
                    left: 0,
                    top: fms.by(6, 7),
                    child: Container(
                      width: dot,
                      height: dot,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: fms.by(c.surface, c.outline),
                        border: fms.by(
                          Border.all(color: c.onPrimaryContainer, width: 3),
                          null,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: fms.by(24, 20), bottom: 18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 14,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.title,
                                style: soft.copyWith(
                                  color: c.onSurface,
                                  fontSize: fms.by(fms.text, fms.text - 1),
                                  fontWeight: fms.by(fms.bold, fms.semi),
                                ),
                              ),
                              if (e.note != null) Text(e.note!, style: soft),
                            ],
                          ),
                        ),
                        Text(e.time, style: soft),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _info(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final TextStyle text = TextStyle(
      color: c.onSurface,
      fontSize: fms.by(fms.text, fms.text - 1),
      height: 1.5,
      fontWeight: fms.by(fms.semi, FontWeight.w400),
    );
    return Column(
      children: [
        const SizedBox(height: 6),
        for (final MapEntry<String, String> e in widget.info.entries)
          Container(
            padding: EdgeInsets.symmetric(vertical: fms.by(12, 10)),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.outlineVariant)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    e.key,
                    style: text.copyWith(
                      color: c.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                Expanded(child: SelectableText(e.value, style: text)),
              ],
            ),
          ),
      ],
    );
  }
}

/// A checkered table cloth.
class _FmsClothPainter extends CustomPainter {
  const _FmsClothPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color.withValues(alpha: 0.62);
    canvas.clipRect(Offset.zero & size);
    for (double y = 0; y < size.height; y += 42) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 21), paint);
    }
    for (double x = 0; x < size.width; x += 42) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 21, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_FmsClothPainter old) => old.color != color;
}
