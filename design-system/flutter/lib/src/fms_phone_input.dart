import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu negara di [FmsPhoneField].
@immutable
class FmsDial {
  const FmsDial(
    this.code,
    this.dial,
    this.groups,
    this.min,
    this.max,
    this.id,
    this.en,
  );

  final String code;
  final String dial;

  /// Cara angkanya dikelompokkan, misalnya 3-4-5.
  final List<int> groups;
  final int min;
  final int max;
  final String id;
  final String en;

  static const List<FmsDial> all = [
    FmsDial('ID', '62', [3, 4, 5], 9, 12, 'Indonesia', 'Indonesia'),
    FmsDial('MY', '60', [2, 4, 4], 8, 10, 'Malaysia', 'Malaysia'),
    FmsDial('SG', '65', [4, 4], 8, 8, 'Singapura', 'Singapore'),
    FmsDial('BN', '673', [3, 4], 7, 7, 'Brunei', 'Brunei'),
    FmsDial('TL', '670', [4, 4], 7, 8, 'Timor Leste', 'Timor-Leste'),
    FmsDial('TH', '66', [2, 3, 4], 8, 9, 'Thailand', 'Thailand'),
    FmsDial('VN', '84', [3, 3, 3], 9, 10, 'Vietnam', 'Vietnam'),
    FmsDial('PH', '63', [3, 3, 4], 10, 10, 'Filipina', 'Philippines'),
    FmsDial('KH', '855', [2, 3, 4], 8, 9, 'Kamboja', 'Cambodia'),
    FmsDial('LA', '856', [2, 4, 4], 8, 10, 'Laos', 'Laos'),
    FmsDial('MM', '95', [2, 3, 4], 7, 10, 'Myanmar', 'Myanmar'),
    FmsDial('AU', '61', [3, 3, 3], 9, 9, 'Australia', 'Australia'),
    FmsDial('NZ', '64', [2, 3, 4], 8, 10, 'Selandia Baru', 'New Zealand'),
    FmsDial('JP', '81', [2, 4, 4], 9, 10, 'Jepang', 'Japan'),
    FmsDial('KR', '82', [2, 4, 4], 8, 10, 'Korea Selatan', 'South Korea'),
    FmsDial('CN', '86', [3, 4, 4], 11, 11, 'Tiongkok', 'China'),
    FmsDial('HK', '852', [4, 4], 8, 8, 'Hong Kong', 'Hong Kong'),
    FmsDial('TW', '886', [3, 3, 3], 8, 9, 'Taiwan', 'Taiwan'),
    FmsDial('IN', '91', [5, 5], 10, 10, 'India', 'India'),
    FmsDial('SA', '966', [2, 3, 4], 8, 9, 'Arab Saudi', 'Saudi Arabia'),
    FmsDial('AE', '971', [2, 3, 4], 8, 9, 'Uni Emirat Arab', 'UAE'),
    FmsDial('TR', '90', [3, 3, 4], 10, 10, 'Turki', 'Türkiye'),
    FmsDial('EG', '20', [3, 3, 4], 9, 10, 'Mesir', 'Egypt'),
    FmsDial('GB', '44', [4, 6], 9, 10, 'Britania Raya', 'United Kingdom'),
    FmsDial('NL', '31', [1, 4, 4], 9, 9, 'Belanda', 'Netherlands'),
    FmsDial('DE', '49', [3, 4, 4], 7, 11, 'Jerman', 'Germany'),
    FmsDial('FR', '33', [1, 2, 2, 2, 2], 9, 9, 'Prancis', 'France'),
    FmsDial('US', '1', [3, 3, 4], 10, 10, 'Amerika Serikat', 'United States'),
  ];

  /// 81234567890 menjadi 812 3456 7890.
  String format(String digits) {
    final List<String> parts = [];
    int at = 0;
    for (int i = 0; i < groups.length && at < digits.length; i++) {
      final int end = i == groups.length - 1
          ? digits.length
          : (at + groups[i]).clamp(0, digits.length);
      parts.add(digits.substring(at, end));
      at = end;
    }
    return parts.join(' ');
  }
}

/// Nomor HP dengan kode negara. Nomor yang ditempel lengkap memilih negaranya.
class FmsPhoneField extends StatefulWidget {
  const FmsPhoneField({
    super.key,
    this.label,
    this.helper,
    this.country = 'ID',
    this.countries,
    this.onChanged,
  });

  final String? label;
  final String? helper;

  /// Negara awal.
  final String country;

  /// Batasi pilihannya, misalnya `['ID', 'MY', 'SG']`.
  final List<String>? countries;

  /// Nomor lengkap seperti +6281234567890, dan apakah angkanya cukup.
  final void Function(String number, bool valid)? onChanged;

  @override
  State<FmsPhoneField> createState() => _FmsPhoneFieldState();
}

class _FmsPhoneFieldState extends State<FmsPhoneField> {
  final TextEditingController _text = TextEditingController();
  final TextEditingController _find = TextEditingController();
  final FocusNode _focus = FocusNode();
  late FmsDial _country = _all.firstWhere(
    (FmsDial c) => c.code == widget.country,
    orElse: () => _all.first,
  );
  bool _open = false;
  bool _left = false;

  List<FmsDial> get _all => [
    for (final FmsDial c in FmsDial.all)
      if (widget.countries?.contains(c.code) ?? true) c,
  ];
  String get _digits => _text.text.replaceAll(RegExp(r'\D'), '');
  bool get _full => _digits.length >= _country.min;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _left = !_focus.hasFocus));
  }

  @override
  void dispose() {
    _text.dispose();
    _find.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _tell() =>
      widget.onChanged?.call(_full ? '+${_country.dial}$_digits' : '', _full);

  TextEditingValue _read(TextEditingValue old, TextEditingValue now) {
    String only(String text) => text.replaceAll(RegExp(r'\D'), '');
    String number = only(now.text);
    int cut = 0;
    // A pasted +62 or 0062 also chooses the country.
    final Match? sign = RegExp(r'^\s*(\+|00)').firstMatch(now.text);
    if (sign != null) {
      final String abroad = sign[1] == '00' ? number.substring(2) : number;
      final List<FmsDial> found =
          _all.where((FmsDial c) => abroad.startsWith(c.dial)).toList()..sort(
            (FmsDial a, FmsDial b) => b.dial.length.compareTo(a.dial.length),
          );
      if (found.isEmpty) return now;
      cut = number.length - abroad.length + found.first.dial.length;
      _country = found.first;
    }
    // The 0 in front belongs to calls inside the country.
    if (number.length > cut && number[cut] == '0') cut++;
    number = number.substring(cut);
    if (number.length > _country.max) {
      number = number.substring(0, _country.max);
    }
    final String text = _country.format(number);
    final int caret = now.selection.end.clamp(0, now.text.length);
    final int before = (only(now.text.substring(0, caret)).length - cut).clamp(
      0,
      number.length,
    );
    int at = 0;
    for (int seen = 0; seen < before; at++) {
      if (text[at] != ' ') seen++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at),
    );
  }

  void _pick(FmsDial country) {
    setState(() {
      _country = country;
      _open = false;
      final String digits = _digits;
      _text.text = country.format(
        digits.length > country.max ? digits.substring(0, country.max) : digits,
      );
    });
    _focus.requestFocus();
    _tell();
  }

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;
    final int missing = _country.min - _digits.length;
    final bool short = _left && _digits.isNotEmpty && missing > 0;

    Widget badge(String code) => Container(
      width: fms.by(32, 28),
      height: fms.by(22, 19),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fms.by(c.onSurface, c.surfaceContainerHighest),
        borderRadius: BorderRadius.circular(fms.by(5, 3)),
      ),
      child: Text(
        code,
        style: TextStyle(
          color: fms.by(c.surface, c.onSurface),
          fontSize: fms.by(12, 11),
          fontWeight: fms.bold,
        ),
      ),
    );

    Widget panel(BuildContext context) => StatefulBuilder(
      builder: (BuildContext context, StateSetter refresh) {
        final String q = _find.text.trim().toLowerCase().replaceFirst('+', '');
        final List<FmsDial> hits = [
          for (final FmsDial d in _all)
            if (q.isEmpty ||
                fms.say(d.id, d.en).toLowerCase().contains(q) ||
                d.dial.startsWith(q) ||
                d.code.toLowerCase() == q)
              d,
        ];
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FmsFindField(
              controller: _find,
              hint: fms.say('Cari negara atau kode', 'Find a country or code'),
              autofocus: true,
              onChanged: (_) => refresh(() {}),
              onSubmitted: hits.isEmpty ? null : () => _pick(hits.first),
            ),
            const SizedBox(height: 6),
            if (hits.isEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(fms.say('Tidak ada', 'Not found')),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final FmsDial d in hits)
                      FmsRow(
                        selected: d == _country,
                        onTap: () => _pick(d),
                        leading: badge(d.code),
                        trailing: Text('+${d.dial}'),
                        child: Text(
                          fms.say(d.id, d.en),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );

    return FmsFieldBox(
      label: widget.label,
      helper: widget.helper,
      error: short
          ? fms.say('Kurang $missing angka lagi', '$missing more digits needed')
          : null,
      active: _focus.hasFocus || _open,
      onTap: _focus.requestFocus,
      padding: const EdgeInsets.only(left: 4),
      wrap: (Widget box) => FmsPopover(
        open: _open,
        onClose: () => setState(() => _open = false),
        panel: panel,
        child: box,
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            expanded: _open,
            label:
                '${fms.say('Kode negara', 'Country code')}: '
                '${fms.say(_country.id, _country.en)} +${_country.dial}',
            excludeSemantics: true,
            child: InkWell(
              onTap: () => setState(() {
                _find.clear();
                _open = !_open;
              }),
              borderRadius: BorderRadius.circular(fms.fieldRadius),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                child: Row(
                  spacing: 7,
                  children: [
                    // The badge turns over when a pasted number changes it.
                    AnimatedSwitcher(
                      duration: fms.time(420),
                      switchInCurve: fms.spring,
                      transitionBuilder: (Widget child, Animation<double> a) =>
                          ScaleTransition(scale: a, child: child),
                      child: KeyedSubtree(
                        key: ValueKey<String>(_country.code),
                        child: badge(_country.code),
                      ),
                    ),
                    Text(
                      '+${_country.dial}',
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: fms.text,
                        fontWeight: fms.by(fms.semi, FontWeight.w400),
                      ),
                    ),
                    Icon(
                      _open
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 20,
                      color: c.onSurface,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: FmsPlainInput(
              controller: _text,
              focusNode: _focus,
              label: widget.label,
              hint: _country.format(
                '81234567890'.substring(0, _country.max.clamp(0, 11)),
              ),
              keyboardType: TextInputType.phone,
              formatters: [TextInputFormatter.withFunction(_read)],
              onChanged: (_) {
                setState(() {});
                _tell();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: AnimatedScale(
              duration: fms.time(320),
              curve: fms.spring,
              scale: _full ? 1 : 0,
              child: Icon(
                Icons.check_rounded,
                size: fms.by(24, 20),
                color: FmsTone.ok.of(c),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
