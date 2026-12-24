import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu pesan di [FmsBanner].
@immutable
class FmsBannerMessage {
  const FmsBannerMessage(this.text, {this.action, this.onTap});

  final String text;

  /// Teks tautan di belakang pesan.
  final String? action;
  final VoidCallback? onTap;
}

/// Bilah tipis di atas halaman untuk satu atau beberapa pengumuman.
class FmsBanner extends StatefulWidget {
  const FmsBanner({
    super.key,
    required this.messages,
    this.tone = FmsTone.brand,
    this.onClose,
  });

  final List<FmsBannerMessage> messages;
  final FmsTone tone;

  /// Dipanggil saat ditutup. Kosong berarti tidak bisa ditutup.
  final VoidCallback? onClose;

  @override
  State<FmsBanner> createState() => _FmsBannerState();
}

class _FmsBannerState extends State<FmsBanner> {
  int _at = 0;
  int _way = 1;
  bool _gone = false;

  void _go(int by) => setState(() {
    _way = by;
    _at = (_at + by) % widget.messages.length;
  });

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final bool brand = widget.tone == FmsTone.brand;
    final Color back = fms.by(
      brand ? c.primary : widget.tone.of(c),
      brand ? c.primaryContainer : widget.tone.fill(c),
    );
    final Color front = fms.by(brand ? c.onPrimary : c.surface, c.onSurface);
    final FmsBannerMessage now = widget.messages[_at];
    final bool many = widget.messages.length > 1;

    Widget arrow(IconData icon, String label, VoidCallback onTap) =>
        FmsIconTap(icon, label: label, onTap: onTap, size: 36, color: front);

    return AnimatedSize(
      duration: fms.time(280),
      alignment: Alignment.topCenter,
      child: _gone
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              constraints: BoxConstraints(minHeight: fms.buttonHeight - 2),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: back,
                border: fms.corporate
                    ? Border(bottom: BorderSide(color: c.outlineVariant))
                    : null,
              ),
              child: Row(
                children: [
                  if (many)
                    arrow(
                      Icons.chevron_left_rounded,
                      fms.say('Pengumuman sebelumnya', 'Previous'),
                      () => _go(-1),
                    ),
                  if (many)
                    arrow(
                      Icons.chevron_right_rounded,
                      fms.say('Pengumuman berikutnya', 'Next'),
                      () => _go(1),
                    ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: fms.time(420),
                      switchInCurve: fms.spring,
                      transitionBuilder: (Widget child, Animation<double> a) {
                        final bool coming = child.key == ValueKey<int>(_at);
                        return AnimatedBuilder(
                          animation: a,
                          builder: (BuildContext context, Widget? child) =>
                              Opacity(
                                opacity: a.value.clamp(0.0, 1.0),
                                // Rolls like the drum of a counter.
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..setEntry(3, 2, 0.002)
                                    ..rotateX(
                                      fms.lively
                                          ? (1 - a.value) *
                                                1.4 *
                                                _way *
                                                (coming ? -1 : 1)
                                          : 0,
                                    ),
                                  child: child,
                                ),
                              ),
                          child: child,
                        );
                      },
                      child: Semantics(
                        key: ValueKey<int>(_at),
                        liveRegion: true,
                        child: Text.rich(
                          TextSpan(
                            text: now.text,
                            children: [
                              if (now.action != null)
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: InkWell(
                                    onTap: now.onTap ?? () {},
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 4,
                                      ),
                                      child: Text(
                                        now.action!,
                                        style: TextStyle(
                                          color: front,
                                          fontSize: fms.text - 1,
                                          fontWeight: fms.by(
                                            fms.bold,
                                            fms.semi,
                                          ),
                                          decoration: TextDecoration.underline,
                                          decorationColor: front,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: front,
                            fontSize: fms.text - 1,
                            fontWeight: fms.by(fms.semi, FontWeight.w400),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (widget.onClose != null)
                    arrow(
                      Icons.close_rounded,
                      fms.say('Tutup pengumuman', 'Close'),
                      () {
                        setState(() => _gone = true);
                        widget.onClose!();
                      },
                    ),
                ],
              ),
            ),
    );
  }
}
