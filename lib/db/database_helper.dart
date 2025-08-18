import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/tarefa.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'tarefas.db');
    return await openDatabase(
      path,
      version: 2, // Versão incrementada para suportar novos campos
      onCreate: _onCreate,
      onUpgrade: _onUpgrade, // Adicionado método de upgrade
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(
        '''
      CREATE TABLE tarefas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT,
        descricao TEXT,
        concluida INTEGER,
        dataCriacao TEXT,
        categoria TEXT,    -- Novo campo
        prioridade INTEGER -- Novo campo
      )
      '''
    );
  }

  // Método para lidar com upgrades de banco de dados
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Adiciona as novas colunas se a versão antiga for menor que 2
      await db.execute('ALTER TABLE tarefas ADD COLUMN categoria TEXT;');
      await db.execute('ALTER TABLE tarefas ADD COLUMN prioridade INTEGER;');
    }
  }

  Future<int> insertTarefa(Tarefa tarefa) async {
    Database db = await database;
    return await db.insert('tarefas', tarefa.toMap());
  }

  Future<List<Tarefa>> getTarefas() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tarefas');
    return List.generate(maps.length, (i) {
      return Tarefa.fromMap(maps[i]);
    });
  }

  Future<int> updateTarefa(Tarefa tarefa) async {
    Database db = await database;
    return await db.update(
      'tarefas',
      tarefa.toMap(),
      where: 'id = ?',
      whereArgs: [tarefa.id],
    );
  }

  Future<int> deleteTarefa(int id) async {
    Database db = await database;
    return await db.delete(
      'tarefas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

