import 'package:flutter/material.dart';
import 'models/journal_models.dart';
import 'utils/database_helper.dart';

void main() {
  runApp(const MaterialApp(
    home: TimelineScreen(),
    debugShowCheckedModeBanner: false,
  ));
}

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});
  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  late Future<List<JournalEntry>> _entries;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _entries = DatabaseHelper.instance.getEntries(query: _search.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мій Щоденник (Web Optimized)'),
        backgroundColor: Colors.blue.shade100,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _search,
              decoration: const InputDecoration(
                hintText: 'Пошук...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (_) => _refresh(),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<JournalEntry>>(
        future: _entries,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (!snap.hasData || snap.data!.isEmpty)
            return const Center(child: Text('Записів ще немає ✍️'));

          return ListView.builder(
            itemCount: snap.data!.length,
            itemBuilder: (context, i) {
              final e = snap.data![i];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: Text(e.mood, style: const TextStyle(fontSize: 30)),
                  title: Text(e.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(e.content),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await DatabaseHelper.instance.deleteEntry(e.id);
                      _refresh();
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final t = TextEditingController();
    final c = TextEditingController();
    String selectedMood = '😊';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: t,
                  decoration: const InputDecoration(labelText: 'Заголовок')),
              TextField(
                  controller: c,
                  decoration: const InputDecoration(labelText: 'Опис'),
                  maxLines: 3),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['😊', '😢', '🔥', '😴']
                    .map((m) => IconButton(
                          onPressed: () =>
                              setModalState(() => selectedMood = m),
                          icon: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                                // Використовуємо .withValues замість застарілого .withOpacity
                                color: selectedMood == m
                                    ? Colors.blue.withValues(alpha: 0.2)
                                    : null,
                                shape: BoxShape.circle),
                            child:
                                Text(m, style: const TextStyle(fontSize: 25)),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50)),
                onPressed: () async {
                  if (t.text.isNotEmpty) {
                    await DatabaseHelper.instance.insertEntry(JournalEntry(
                      id: DateTime.now().millisecondsSinceEpoch,
                      title: t.text,
                      content: c.text,
                      mood: selectedMood,
                      createdAt: DateTime.now(),
                    ));
                    if (mounted) {
                      Navigator.pop(ctx);
                      _refresh();
                    }
                  }
                },
                child: const Text('Зберегти'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
