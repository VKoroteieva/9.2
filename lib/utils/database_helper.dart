import '../models/journal_models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  DatabaseHelper._init();

  // Список, що імітує таблицю в базі
  final List<JournalEntry> _mockDb = [];

  Future<int> insertEntry(JournalEntry entry) async {
    _mockDb.insert(0, entry);
    return entry.id;
  }

  Future<List<JournalEntry>> getEntries({String? query}) async {
    if (query == null || query.isEmpty) return List.from(_mockDb);
    return _mockDb
        .where((e) =>
            e.title.toLowerCase().contains(query.toLowerCase()) ||
            e.content.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  Future<int> deleteEntry(int id) async {
    _mockDb.removeWhere((e) => e.id == id);
    return 1;
  }
}
