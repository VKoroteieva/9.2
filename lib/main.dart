import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;
  double _currentFontSize = 16.0;

  void _updateTheme(String theme) {
    setState(() {
      if (theme == 'light')
        _themeMode = ThemeMode.light;
      else if (theme == 'dark')
        _themeMode = ThemeMode.dark;
      else
        _themeMode = ThemeMode.system;
    });
  }

  void _updateFontSize(double size) {
    setState(() {
      _currentFontSize = size;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Preferences Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: Colors.blue,
        // Застосування шрифту до всієї теми
        textTheme: TextTheme(
          bodyMedium: TextStyle(fontSize: _currentFontSize),
          bodyLarge: TextStyle(fontSize: _currentFontSize + 2),
          titleMedium: TextStyle(fontSize: _currentFontSize + 4),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.blue,
        textTheme: TextTheme(
          bodyMedium: TextStyle(fontSize: _currentFontSize),
          bodyLarge: TextStyle(fontSize: _currentFontSize + 2),
          titleMedium: TextStyle(fontSize: _currentFontSize + 4),
        ),
      ),
      themeMode: _themeMode,
      home: SettingsScreen(
        onThemeChanged: _updateTheme,
        onFontSizeChanged: _updateFontSize,
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final Function(String) onThemeChanged;
  final Function(double) onFontSizeChanged;

  const SettingsScreen({
    super.key,
    required this.onThemeChanged,
    required this.onFontSizeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _name = '';
  int _age = 18;
  String _theme = 'system';
  double _fontSize = 16.0;
  bool _compactMode = false;
  bool _push = true;
  bool _emailNotify = false;
  bool _sounds = true;
  List<String> _categories = ['Tech', 'Books'];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('name') ?? '';
      _age = prefs.getInt('age') ?? 18;
      _theme = prefs.getString('theme') ?? 'system';
      _fontSize = prefs.getDouble('fontSize') ?? 16.0;
      _compactMode = prefs.getBool('compactMode') ?? false;
      _push = prefs.getBool('push') ?? true;
      _emailNotify = prefs.getBool('emailNotify') ?? false;
      _sounds = prefs.getBool('sounds') ?? true;
      _categories = prefs.getStringList('categories') ?? ['Tech', 'Books'];

      _nameController.text = _name;
      widget.onThemeChanged(_theme);
      widget.onFontSizeChanged(_fontSize);
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', _name);
    await prefs.setInt('age', _age);
    await prefs.setString('theme', _theme);
    await prefs.setDouble('fontSize', _fontSize);
    await prefs.setBool('compactMode', _compactMode);
    await prefs.setBool('push', _push);
    await prefs.setBool('emailNotify', _emailNotify);
    await prefs.setBool('sounds', _sounds);
    await prefs.setStringList('categories', _categories);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Збережено!'), duration: Duration(milliseconds: 500)),
    );
  }

  void _exportSettings() {
    Map<String, dynamic> settings = {
      'profile': {'name': _name, 'age': _age},
      'ui': {'theme': _theme, 'fontSize': _fontSize, 'compact': _compactMode},
      'notifications': {
        'push': _push,
        'email': _emailNotify,
        'sounds': _sounds
      },
      'categories': _categories,
    };
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Експорт JSON'),
        content:
            SingleChildScrollView(child: SelectableText(jsonEncode(settings))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('ОК'))
        ],
      ),
    );
  }

  void _reset() {
    setState(() {
      _name = '';
      _age = 18;
      _theme = 'system';
      _fontSize = 16.0;
      _compactMode = false;
      _push = true;
      _emailNotify = false;
      _sounds = true;
      _categories = ['Tech', 'Books'];
      _nameController.clear();
      widget.onThemeChanged(_theme);
      widget.onFontSizeChanged(_fontSize);
    });
    _save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Preferences'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle("Профіль"),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
                labelText: "Ім'я користувача", border: OutlineInputBorder()),
            onChanged: (v) {
              _name = v;
              _save();
            },
          ),
          const SizedBox(height: 16),
          Text('Вік: $_age'),
          Slider(
            value: _age.toDouble(),
            min: 1,
            max: 100,
            onChanged: (v) => setState(() => _age = v.toInt()),
            onChangeEnd: (v) => _save(),
          ),
          _sectionTitle("Вигляд (UI)"),
          const Text('Тема:'),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                  value: 'light',
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode)),
              ButtonSegment(
                  value: 'dark',
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode)),
              ButtonSegment(
                  value: 'system',
                  label: Text('System'),
                  icon: Icon(Icons.brightness_auto)),
            ],
            selected: {_theme},
            onSelectionChanged: (Set<String> s) {
              setState(() => _theme = s.first);
              widget.onThemeChanged(s.first);
              _save();
            },
          ),
          const SizedBox(height: 16),
          Text('Розмір шрифту: ${_fontSize.toInt()}'),
          Slider(
            value: _fontSize,
            min: 12,
            max: 24,
            divisions: 12,
            onChanged: (v) {
              setState(() => _fontSize = v);
              widget.onFontSizeChanged(v); // Динамічне оновлення
            },
            onChangeEnd: (v) => _save(),
          ),
          SwitchListTile(
            title: const Text('Компактний режим'),
            value: _compactMode,
            onChanged: (v) {
              setState(() => _compactMode = v);
              _save();
            },
          ),
          _sectionTitle("Сповіщення"),
          SwitchListTile(
              title: const Text('Push'),
              value: _push,
              onChanged: (v) {
                setState(() => _push = v);
                _save();
              }),
          SwitchListTile(
              title: const Text('Email'),
              value: _emailNotify,
              onChanged: (v) {
                setState(() => _emailNotify = v);
                _save();
              }),
          SwitchListTile(
              title: const Text('Звуки'),
              value: _sounds,
              onChanged: (v) {
                setState(() => _sounds = v);
                _save();
              }),
          _sectionTitle("Категорії"),
          Wrap(
            spacing: 8,
            children: _categories
                .map((c) => InputChip(
                      label: Text(c),
                      onDeleted: () {
                        setState(() => _categories.remove(c));
                        _save();
                      },
                    ))
                .toList(),
          ),
          TextField(
            controller: _categoryController,
            decoration: const InputDecoration(labelText: 'Додати категорію'),
            onSubmitted: (v) {
              if (v.isNotEmpty) {
                setState(() => _categories.add(v));
                _categoryController.clear();
                _save();
              }
            },
          ),
          const SizedBox(height: 40),
          ElevatedButton.icon(
              onPressed: _exportSettings,
              icon: const Icon(Icons.code),
              label: const Text('Експорт JSON')),
          TextButton(
              onPressed: _reset,
              child: const Text('Скинути все',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue)),
          const Divider(),
        ],
      ),
    );
  }
}
