import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

/// Satu kolom di [FmsForm].
@immutable
class FmsFormFieldSpec {
  const FmsFormFieldSpec({
    required this.name,
    required this.label,
    this.value = '',
    this.validator,
    this.keyboardType,
    this.lines = 1,
  });

  final String name;
  final String label;
  final String value;

  /// Mengembalikan pesan galat atau null. Kosong berarti boleh tidak diisi.
  final String? Function(String value)? validator;
  final TextInputType? keyboardType;
  final int lines;
}

/// Sekelompok kolom dengan satu judul.
@immutable
class FmsFormSection {
  const FmsFormSection(this.title, this.fields);

  final String title;
  final List<FmsFormFieldSpec> fields;
}

/// Form yang mengumpulkan semua galat di atas saat dikirim.
class FmsForm extends StatefulWidget {
  const FmsForm({
    super.key,
    required this.sections,
    required this.onSubmit,
    required this.submitLabel,
  });

  final List<FmsFormSection> sections;

  /// Dipanggil setelah semua benar, dengan nama kolom dan isinya.
  final ValueChanged<Map<String, String>> onSubmit;
  final String submitLabel;

  @override
  State<FmsForm> createState() => _FmsFormState();
}

class _FmsFormState extends State<FmsForm> {
  FmsTokens get _fms => FmsTokens.of(context);

  late final List<FmsFormFieldSpec> _fields = [
    for (final FmsFormSection section in widget.sections) ...section.fields,
  ];
  late final Map<String, TextEditingController> _text = {
    for (final FmsFormFieldSpec f in _fields)
      f.name: TextEditingController(text: f.value),
  };
  late final Map<String, FocusNode> _focus = {
    for (final FmsFormFieldSpec f in _fields) f.name: FocusNode(),
  };
  final GlobalKey _summary = GlobalKey();
  bool _tried = false; // problems only show after the first attempt to send

  @override
  void initState() {
    super.initState();
    for (final FocusNode node in _focus.values) {
      node.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final TextEditingController text in _text.values) {
      text.dispose();
    }
    for (final FocusNode node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  String? _wrong(FmsFormFieldSpec f) =>
      _tried ? f.validator?.call(_text[f.name]!.text.trim()) : null;

  void _send() {
    setState(() => _tried = true);
    if (_fields.every((FmsFormFieldSpec f) => _wrong(f) == null)) {
      widget.onSubmit({
        for (final FmsFormFieldSpec f in _fields)
          f.name: _text[f.name]!.text.trim(),
      });
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? box = _summary.currentContext;
      if (box == null) return;
      Scrollable.ensureVisible(
        box,
        alignment: 0.1,
        duration: _fms.time(300),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _errors(List<FmsFormFieldSpec> wrong) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final int n = wrong.length;
    return Semantics(
      key: _summary,
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
        decoration: BoxDecoration(
          color: Color.alphaBlend(c.error.withValues(alpha: 0.09), c.surface),
          borderRadius: BorderRadius.circular(_fms.fieldRadius),
          border: Border.all(
            color: c.error.withValues(alpha: 0.45),
            width: _fms.line,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _fms.say(
                '$n hal perlu diperbaiki sebelum dikirim',
                '$n ${n == 1 ? 'thing' : 'things'} to fix before sending',
              ),
              style: TextStyle(
                color: c.onSurface,
                fontSize: _fms.text,
                fontWeight: _fms.by(_fms.bold, _fms.semi),
              ),
            ),
            for (final FmsFormFieldSpec f in wrong)
              Semantics(
                link: true,
                child: InkWell(
                  onTap: () => _focus[f.name]!.requestFocus(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(
                      _wrong(f)!,
                      style: TextStyle(
                        color: c.error,
                        fontSize: _fms.text - 1,
                        decoration: TextDecoration.underline,
                        decorationColor: c.error,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final List<FmsFormFieldSpec> wrong = [
      for (final FmsFormFieldSpec f in _fields)
        if (_wrong(f) != null) f,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSize(
          duration: _fms.time(260),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: wrong.isEmpty
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: _errors(wrong),
                ),
        ),
        for (final FmsFormSection section in widget.sections) ...[
          Semantics(
            header: true,
            child: Text(
              section.title,
              style: TextStyle(
                color: c.onSurface,
                fontSize: _fms.font(19),
                fontWeight: _fms.by(_fms.heavy, _fms.semi),
              ),
            ),
          ),
          SizedBox(height: _fms.by(12, 10)),
          for (final FmsFormFieldSpec f in section.fields)
            Padding(
              padding: EdgeInsets.only(bottom: _fms.by(14, 12)),
              child: FmsFieldBox(
                label: f.validator == null
                    ? '${f.label} ${_fms.say('(opsional)', '(optional)')}'
                    : f.label,
                error: _wrong(f),
                active: _focus[f.name]!.hasFocus,
                padding: EdgeInsets.symmetric(
                  horizontal: _fms.fieldPad,
                  vertical: f.lines > 1 ? 12 : 0,
                ),
                child: FmsPlainInput(
                  controller: _text[f.name]!,
                  focusNode: _focus[f.name],
                  label: f.label,
                  lines: f.lines,
                  keyboardType: f.keyboardType,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
          SizedBox(height: _fms.by(10, 8)),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: Semantics(
            button: true,
            child: Material(
              color: c.primary,
              borderRadius: BorderRadius.circular(_fms.buttonRadius),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _send,
                child: Container(
                  width: _fms.by(double.infinity, null),
                  height: _fms.buttonHeight,
                  padding: EdgeInsets.symmetric(horizontal: _fms.buttonPad),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      widget.submitLabel,
                      style: TextStyle(
                        color: c.onPrimary,
                        fontSize: _fms.text,
                        fontWeight: _fms.by(_fms.bold, _fms.semi),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
