import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:to_do_app/core/models/task_model.dart';

class TaskRepository {
  static const _table = 'Tasks';
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'firstDatabase.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE $_table (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT,
          startAt TEXT ,
          endAt TEXT ,
          status TEXT NOT NULL DEFAULT 'pending',
          priority TEXT NOT NULL DEFAULT 'low',
          category TEXT NOT NULL DEFAULT 'others',
          subtasks TEXT NOT NULL DEFAULT '[]',
          createdAt TEXT
        )
      '''),
      onUpgrade: (db, oldVersion, _) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE $_table ADD COLUMN createdAt TEXT');
        }
      },
    );
  }

  Future<List<TaskModel>> getAll() async {
    final db = await _database;
    final rows = await db.query(_table, orderBy: 'endAt IS NULL, endAt ASC');
    return rows.map(TaskModel.fromMap).toList();
  }

  Future<TaskModel> insert(TaskModel task) async {
    final db = await _database;
    final stamped = task.copyWith(createdAt: task.createdAt ?? DateTime.now());
    final id = await db.insert(_table, stamped.toMap());
    return stamped.copyWith(id: id);
  }

  Future<void> update(TaskModel task) async {
    final db = await _database;
    final values = task.toMap()
      ..remove('id')
      ..remove('createdAt');
    await db.update(_table, values, where: 'id = ?', whereArgs: [task.id]);
  }

  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
