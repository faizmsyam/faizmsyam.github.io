// FMS Design System | MIT License | (c) 2026 FMS Projects
import 'package:material_ui/material_ui.dart';
import 'package:fms_ui/fms_ui.dart';

import 'demos.dart';

void main() => runApp(const CatalogApp());

/// Every widget of the design system in one app. The samples are in demos.dart.
class CatalogApp extends StatefulWidget {
  const CatalogApp({super.key});

  @override
  State<CatalogApp> createState() => _CatalogAppState();
}

class _CatalogAppState extends State<CatalogApp> {
  bool _dark = false;
  bool _corporate = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FMS Design System',
      debugShowCheckedModeBanner: false,
      theme: _corporate ? FmsTheme.corporate() : FmsTheme.light(),
      darkTheme: _corporate
          ? FmsTheme.corporate(Brightness.dark)
          : FmsTheme.dark(),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: CatalogPage(
        onToggleDark: () => setState(() => _dark = !_dark),
        onToggleStyle: () => setState(() => _corporate = !_corporate),
      ),
    );
  }
}

class CatalogPage extends StatefulWidget {
  const CatalogPage({
    super.key,
    required this.onToggleDark,
    required this.onToggleStyle,
  });

  final VoidCallback onToggleDark;
  final VoidCallback onToggleStyle;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String _group = groups.first;

  void _pick(String group, BuildContext tab) {
    setState(() => _group = group);
    Scrollable.ensureVisible(
      tab,
      alignment: 0.5,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final FmsTokens fms = FmsTokens.of(context);
    final Color bar = fms.by(c.primary, c.surface);
    final Color ink = fms.by(c.onPrimary, c.onSurface);
    final List<Demo> shown = [
      for (final Demo demo in demos)
        if (demo.group == _group) demo,
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: bar,
        foregroundColor: ink,
        title: Text(
          'FMS Design System',
          style: TextStyle(fontWeight: fms.heavy),
        ),
        actions: [
          TextButton(
            onPressed: widget.onToggleStyle,
            style: TextButton.styleFrom(foregroundColor: ink),
            child: Text(fms.corporate ? 'Corporate' : 'Global'),
          ),
          IconButton(
            tooltip: 'Ganti terang atau gelap',
            onPressed: widget.onToggleDark,
            icon: const Icon(Icons.contrast_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Material(
            color: bar,
            child: SizedBox(
              height: 60,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                itemCount: groups.length,
                separatorBuilder: (BuildContext context, int i) =>
                    const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int i) {
                  final bool on = groups[i] == _group;
                  return Builder(
                    builder: (BuildContext tab) => TextButton(
                      onPressed: () => _pick(groups[i], tab),
                      style: TextButton.styleFrom(
                        backgroundColor: on
                            ? fms.by(c.onPrimary, c.primaryContainer)
                            : Colors.transparent,
                        foregroundColor: on
                            ? fms.by(c.primary, c.onPrimaryContainer)
                            : ink,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(fms.radius),
                        ),
                      ),
                      child: Text(groups[i]),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              key: PageStorageKey<String>(_group),
              padding: EdgeInsets.fromLTRB(
                20,
                24,
                20,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: shown.length,
              separatorBuilder: (BuildContext context, int i) =>
                  const Divider(height: 56),
              itemBuilder: (BuildContext context, int i) =>
                  _DemoTile(demo: shown[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoTile extends StatelessWidget {
  const _DemoTile({required this.demo});

  final Demo demo;

  void _openScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => Scaffold(body: demo.build()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          container: true,
          child: Text(
            demo.name,
            style: TextStyle(
              color: c.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(demo.hint, style: TextStyle(color: c.onSurfaceVariant)),
        const SizedBox(height: 20),
        if (demo.isScreen)
          FmsButton(
            label: 'Buka layar penuh',
            onPressed: () => _openScreen(context),
          )
        else
          SizedBox(width: double.infinity, child: Center(child: demo.build())),
      ],
    );
  }
}
