import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() => runApp(ChangeNotifierProvider(
      create: (_) => NoteProvider(),
      child: const MaterialApp(home: NoteListScreen()),
    ));

class NoteProvider extends ChangeNotifier {
  final List<String> _notes = [];
  List<String> get notes => _notes;
  void addNote(String title) {
    _notes.add(title);
    notifyListeners();
  }
}

class NoteListScreen extends StatelessWidget {
  const NoteListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NoteProvider>().notes;
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: notes.isEmpty
          ? const Center(
              child: Text('Empty State')) // Вимога: Empty State [cite: 197]
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, i) => ListTile(
                title: Text(notes[i]), // Вимога: ListTile [cite: 199]
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NoteFormScreen()),
        ),
        child: const Icon(Icons.add), // Вимога: FAB button [cite: 200]
      ),
    );
  }
}

class NoteFormScreen extends StatefulWidget {
  const NoteFormScreen({super.key});
  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Note')),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(children: [
            TextFormField(
              key: const Key('title_field'), // Важливо для Finders [cite: 171]
              controller: _controller,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) =>
                  v!.isEmpty ? 'Error: Empty' : null, // Валідація [cite: 192]
            ),
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  context.read<NoteProvider>().addNote(_controller.text);
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ]),
        ),
      ),
    );
  }
}
