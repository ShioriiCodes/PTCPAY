import '../core/database/database_helper.dart';
import '../models/student_model.dart';

/// Repository for student database operations
class StudentRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  /// Create a new student
  Future<Student?> createStudent(Student student) async {
    try {
      final db = await _databaseHelper.database;
      
      // Check if student number already exists
      final existingStudent = await getStudentByNumber(student.studentNo);
      if (existingStudent != null) {
        return null; // Student number already exists
      }

      final id = await db.insert(
        'students',
        student.toMap(),
      );

      return student.copyWith(id: id);
    } catch (e) {
      throw Exception('Failed to create student: $e');
    }
  }

  /// Update existing student
  Future<Student?> updateStudent({
    required int studentId,
    String? studentNo,
    String? firstname,
    String? middlename,
    String? lastname,
    String? suffix,
    String? course,
    String? yearLevel,
    String? campus,
    String? status,
  }) async {
    try {
      final db = await _databaseHelper.database;
      
      // Get current student data
      final currentStudents = await db.query(
        'students',
        where: 'id = ?',
        whereArgs: [studentId],
      );
      
      if (currentStudents.isEmpty) {
        return null;
      }
      
      // Prepare update data
      final updateData = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (studentNo != null) {
        // Check if new student number already exists (excluding current student)
        final existingStudent = await getStudentByNumber(studentNo);
        if (existingStudent != null && existingStudent.id != studentId) {
          return null; // Student number already exists
        }
        updateData['student_no'] = studentNo;
      }
      if (firstname != null) updateData['firstname'] = firstname;
      if (middlename != null) updateData['middlename'] = middlename;
      if (lastname != null) updateData['lastname'] = lastname;
      if (suffix != null) updateData['suffix'] = suffix;
      if (course != null) updateData['course'] = course;
      if (yearLevel != null) updateData['year_level'] = yearLevel;
      if (campus != null) updateData['campus'] = campus;
      if (status != null) updateData['status'] = status;
      
      final result = await db.update(
        'students',
        updateData,
        where: 'id = ?',
        whereArgs: [studentId],
      );
      
      if (result > 0) {
        // Return updated student
        final updatedStudents = await db.query(
          'students',
          where: 'id = ?',
          whereArgs: [studentId],
        );
        
        if (updatedStudents.isNotEmpty) {
          return Student.fromMap(updatedStudents.first);
        }
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to update student: $e');
    }
  }

  /// Delete student (soft delete by changing status to INACTIVE)
  Future<bool> deleteStudent(int studentId) async {
    try {
      final db = await _databaseHelper.database;
      
      final result = await db.update(
        'students',
        {
          'status': 'INACTIVE',
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [studentId],
      );
      
      return result > 0;
    } catch (e) {
      throw Exception('Failed to delete student: $e');
    }
  }

  /// Get all students
  Future<List<Student>> getAllStudents() async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'students',
        orderBy: 'lastname, firstname ASC',
      );
      
      return List.generate(maps.length, (i) {
        return Student.fromMap(maps[i]);
      });
    } catch (e) {
      throw Exception('Failed to get all students: $e');
    }
  }

  /// Get student by ID
  Future<Student?> getStudentById(int studentId) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'students',
        where: 'id = ?',
        whereArgs: [studentId],
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        return Student.fromMap(maps.first);
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to get student by ID: $e');
    }
  }

  /// Get student by student number
  Future<Student?> getStudentByNumber(String studentNumber) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'students',
        where: 'student_no = ?',
        whereArgs: [studentNumber],
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        return Student.fromMap(maps.first);
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to get student by number: $e');
    }
  }

  /// Search students by multiple criteria
  Future<List<Student>> searchStudents({
    String? studentNumber,
    String? firstname,
    String? lastname,
    String? course,
    String? campus,
    String? status,
    String? yearLevel,
  }) async {
    try {
      final db = await _databaseHelper.database;
      
      String whereClause = '';
      List<dynamic> whereArgs = [];
      
      if (studentNumber != null && studentNumber.isNotEmpty) {
        whereClause += 'student_no LIKE ?';
        whereArgs.add('%$studentNumber%');
      }
      
      if (firstname != null && firstname.isNotEmpty) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'firstname LIKE ?';
        whereArgs.add('%$firstname%');
      }
      
      if (lastname != null && lastname.isNotEmpty) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'lastname LIKE ?';
        whereArgs.add('%$lastname%');
      }
      
      if (course != null && course.isNotEmpty) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'course = ?';
        whereArgs.add(course);
      }
      
      if (campus != null && campus.isNotEmpty) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'campus = ?';
        whereArgs.add(campus);
      }
      
      if (status != null && status.isNotEmpty) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'status = ?';
        whereArgs.add(status);
      }
      
      if (yearLevel != null && yearLevel.isNotEmpty) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'year_level = ?';
        whereArgs.add(yearLevel);
      }
      
      final List<Map<String, dynamic>> maps = await db.query(
        'students',
        where: whereClause.isNotEmpty ? whereClause : null,
        whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
        orderBy: 'lastname, firstname ASC',
      );
      
      return List.generate(maps.length, (i) {
        return Student.fromMap(maps[i]);
      });
    } catch (e) {
      throw Exception('Failed to search students: $e');
    }
  }

  /// Get student count by status
  Future<Map<String, int>> getStudentCountByStatus() async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT status, COUNT(*) as count
        FROM students
        GROUP BY status
      ''');
      
      final Map<String, int> result = {};
      for (final map in maps) {
        result[map['status'] as String] = map['count'] as int;
      }
      
      return result;
    } catch (e) {
      throw Exception('Failed to get student count by status: $e');
    }
  }

  /// Get total student count
  Future<int> getTotalStudentCount() async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM students');
      
      return result.first['count'] as int;
    } catch (e) {
      throw Exception('Failed to get total student count: $e');
    }
  }

  /// Get students by campus
  Future<List<Student>> getStudentsByCampus(String campus) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'students',
        where: 'campus = ?',
        whereArgs: [campus],
        orderBy: 'lastname, firstname ASC',
      );
      
      return List.generate(maps.length, (i) {
        return Student.fromMap(maps[i]);
      });
    } catch (e) {
      throw Exception('Failed to get students by campus: $e');
    }
  }

  /// Get students by course
  Future<List<Student>> getStudentsByCourse(String course) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'students',
        where: 'course = ?',
        whereArgs: [course],
        orderBy: 'lastname, firstname ASC',
      );
      
      return List.generate(maps.length, (i) {
        return Student.fromMap(maps[i]);
      });
    } catch (e) {
      throw Exception('Failed to get students by course: $e');
    }
  }

  /// Get students by year level
  Future<List<Student>> getStudentsByYearLevel(String yearLevel) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'students',
        where: 'year_level = ?',
        whereArgs: [yearLevel],
        orderBy: 'lastname, firstname ASC',
      );
      
      return List.generate(maps.length, (i) {
        return Student.fromMap(maps[i]);
      });
    } catch (e) {
      throw Exception('Failed to get students by year level: $e');
    }
  }
}
