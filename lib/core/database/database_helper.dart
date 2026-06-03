import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:bcrypt/bcrypt.dart';
import '../constants/app_strings.dart';

/// Database helper class for managing SQLite database operations
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  /// Get the database instance
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDatabase() async {
    // Initialize FFI
    sqfliteFfiInit();
    
    // Set database factory to FFI
    databaseFactory = databaseFactoryFfi;
    
    // Get the application documents directory
    String databasePath;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // For desktop platforms, use the current directory
      databasePath = join(Directory.current.path, AppStrings.databaseName);
    } else {
      // For mobile platforms (future use)
      databasePath = join(await getDatabasesPath(), AppStrings.databaseName);
    }

    // Open the database
    return await openDatabase(
      databasePath,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Create database tables
  Future<void> _onCreate(Database db, int version) async {
    // Create users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fullname TEXT NOT NULL,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        status INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create students table
    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_no TEXT UNIQUE NOT NULL,
        firstname TEXT NOT NULL,
        middlename TEXT,
        lastname TEXT NOT NULL,
        suffix TEXT,
        course TEXT NOT NULL,
        year_level TEXT NOT NULL,
        campus TEXT NOT NULL,
        status TEXT DEFAULT 'ACTIVE',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create fees table
    await db.execute('''
      CREATE TABLE fees (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        academic_year TEXT NOT NULL,
        amount REAL NOT NULL,
        status TEXT DEFAULT 'ACTIVE',
        description TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create payments table
    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        fee_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        receipt_no TEXT NOT NULL UNIQUE,
        payment_date TEXT NOT NULL,
        payment_status TEXT DEFAULT 'PAID',
        remarks TEXT,
        created_by INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY(student_id) REFERENCES students(id),
        FOREIGN KEY(fee_id) REFERENCES fees(id),
        FOREIGN KEY(created_by) REFERENCES users(id)
      )
    ''');

    // Create settings table
    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        setting_key TEXT UNIQUE NOT NULL,
        setting_value TEXT,
        setting_type TEXT DEFAULT 'string',
        description TEXT,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Insert default admin user
    await _insertDefaultAdmin(db);

    // Insert default settings
    await _insertDefaultSettings(db);

    print('Database created successfully with all tables');
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database schema upgrades here
    // This will be used when we need to update the database structure
    print('Database upgraded from version $oldVersion to $newVersion');
  }

  /// Insert default admin user
  Future<void> _insertDefaultAdmin(Database db) async {
    final now = DateTime.now().toIso8601String();
    
    // Hash the default password
    final hashedPassword = BCrypt.hashpw('admin123', BCrypt.gensalt());
    
    await db.insert(
      'users',
      {
        'fullname': 'Administrator',
        'username': 'admin',
        'password': hashedPassword,
        'role': 'admin',
        'status': 1,
        'created_at': now,
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  /// Insert default settings
  Future<void> _insertDefaultSettings(Database db) async {
    final now = DateTime.now().toIso8601String();
    
    final defaultSettings = [
      {
        'setting_key': 'school_name',
        'setting_value': 'Palawan State University - Occidental Cluster 3',
        'setting_type': 'string',
        'description': 'School name for reports and receipts',
        'created_at': now,
        'updated_at': now,
      },
      {
        'setting_key': 'school_year',
        'setting_value': '2024-2025',
        'setting_type': 'string',
        'description': 'Current school year',
        'created_at': now,
        'updated_at': now,
      },
      {
        'setting_key': 'currency',
        'setting_value': 'PHP',
        'setting_type': 'string',
        'description': 'Currency symbol for payments',
        'created_at': now,
        'updated_at': now,
      },
      {
        'setting_key': 'auto_backup',
        'setting_value': 'true',
        'setting_type': 'boolean',
        'description': 'Enable automatic database backup',
        'created_at': now,
        'updated_at': now,
      },
      {
        'setting_key': 'backup_interval',
        'setting_value': '7',
        'setting_type': 'integer',
        'description': 'Backup interval in days',
        'created_at': now,
        'updated_at': now,
      },
    ];

    for (final setting in defaultSettings) {
      await db.insert(
        'settings',
        setting,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  /// Close the database
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }

  /// Get database path
  Future<String> getDatabasePath() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      return join(Directory.current.path, AppStrings.databaseName);
    } else {
      return join(await getDatabasesPath(), AppStrings.databaseName);
    }
  }

  /// Check if database exists
  Future<bool> databaseExists() async {
    final path = await getDatabasePath();
    return File(path).exists();
  }

  /// Backup database
  Future<bool> backupDatabase(String backupPath) async {
    try {
      final dbPath = await getDatabasePath();
      final sourceFile = File(dbPath);
      
      if (await sourceFile.exists()) {
        await sourceFile.copy(backupPath);
        return true;
      }
      return false;
    } catch (e) {
      print('Error backing up database: $e');
      return false;
    }
  }

  /// Restore database
  Future<bool> restoreDatabase(String backupPath) async {
    try {
      final dbPath = await getDatabasePath();
      final backupFile = File(backupPath);
      
      if (await backupFile.exists()) {
        // Close current database connection
        await close();
        
        // Copy backup file
        await backupFile.copy(dbPath);
        
        // Reinitialize database
        _database = await _initDatabase();
        
        return true;
      }
      return false;
    } catch (e) {
      print('Error restoring database: $e');
      return false;
    }
  }

  /// Get database statistics
  Future<Map<String, int>> getDatabaseStats() async {
    final db = await database;
    
    final stats = <String, int>{};
    
    // Get count from each table
    final tables = ['users', 'students', 'fees', 'payments', 'settings'];
    
    for (final table in tables) {
      try {
        final result = await db.rawQuery('SELECT COUNT(*) as count FROM $table');
        stats[table] = result.first['count'] as int;
      } catch (e) {
        stats[table] = 0;
      }
    }
    
    return stats;
  }

  /// Clear all data (for testing purposes)
  Future<void> clearAllData() async {
    final db = await database;
    
    final tables = ['payments', 'fees', 'students', 'users', 'settings'];
    
    for (final table in tables) {
      await db.delete(table);
    }
    
    // Re-insert default data
    await _insertDefaultAdmin(db);
    await _insertDefaultSettings(db);
  }
}
