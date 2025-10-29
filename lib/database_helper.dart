import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'matakuliah.dart';
import 'mahasiswa.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'kampus.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('PRAGMA foreign_keys = ON');

        await db.execute('''
          CREATE TABLE mata_kuliah(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT,
            dosen TEXT,
            sks INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE mahasiswa(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT,
            nim TEXT,
            semester INTEGER,
            idMataKuliah INTEGER,
            FOREIGN KEY (idMataKuliah) REFERENCES mata_kuliah(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // ===================== MATA KULIAH =====================
  Future<int> insertMataKuliah(MataKuliah mk) async {
    final db = await database;
    return await db.insert('mata_kuliah', mk.toMap());
  }

  Future<int> updateMataKuliah(MataKuliah mk) async {
    final db = await database;
    return await db.update(
      'mata_kuliah',
      mk.toMap(),
      where: 'id = ?',
      whereArgs: [mk.id],
    );
  }

  Future<int> deleteMataKuliah(int id) async {
    final db = await database;
    return await db.delete('mata_kuliah', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<MataKuliah>> getMataKuliah() async {
    final db = await database;
    final result = await db.query('mata_kuliah');
    return result.map((e) => MataKuliah.fromMap(e)).toList();
  }

  Future<MataKuliah?> getMataKuliahById(int id) async {
    final db = await database;
    final result = await db.query('mata_kuliah', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) {
      return MataKuliah.fromMap(result.first);
    }
    return null;
  }

  // ===================== MAHASISWA =====================
  Future<int> insertMahasiswa(Mahasiswa mhs) async {
    final db = await database;
    return await db.insert('mahasiswa', mhs.toMap());
  }

  Future<int> updateMahasiswa(Mahasiswa mhs) async {
    final db = await database;
    return await db.update(
      'mahasiswa',
      mhs.toMap(),
      where: 'id = ?',
      whereArgs: [mhs.id],
    );
  }

  Future<int> deleteMahasiswa(int id) async {
    final db = await database;
    return await db.delete('mahasiswa', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Mahasiswa>> getMahasiswaByMataKuliah(int idMataKuliah) async {
    final db = await database;
    final result = await db.query('mahasiswa', where: 'idMataKuliah = ?', whereArgs: [idMataKuliah]);
    return result.map((e) => Mahasiswa.fromMap(e)).toList();
  }

  Future<Mahasiswa?> getMahasiswaById(int id) async {
    final db = await database;
    final result = await db.query('mahasiswa', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) {
      return Mahasiswa.fromMap(result.first);
    }
    return null;
  }
}
