import '../core/database/database_helper.dart';
import '../models/fee_model.dart';

/// Repository for fee database operations
class FeeRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  /// Create a new fee
  Future<Fee?> createFee(Fee fee) async {
    try {
      final db = await _databaseHelper.database;
      
      // Check if academic year already exists
      final existingFee = await getFeeByAcademicYear(fee.academicYear);
      if (existingFee != null) {
        return null; // Academic year already exists
      }

      // If creating an active fee, deactivate all other fees
      if (fee.isActive) {
        await _deactivateAllFees();
      }

      final id = await db.insert(
        'fees',
        fee.toMap(),
      );

      return fee.copyWith(id: id);
    } catch (e) {
      throw Exception('Failed to create fee: $e');
    }
  }

  /// Update existing fee
  Future<Fee?> updateFee({
    required int feeId,
    String? academicYear,
    double? amount,
    String? status,
    String? description,
  }) async {
    try {
      final db = await _databaseHelper.database;
      
      // Get current fee data
      final currentFees = await db.query(
        'fees',
        where: 'id = ?',
        whereArgs: [feeId],
      );
      
      if (currentFees.isEmpty) {
        return null;
      }
      
      // Prepare update data
      final updateData = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (academicYear != null) {
        // Check if new academic year already exists (excluding current fee)
        final existingFee = await getFeeByAcademicYear(academicYear);
        if (existingFee != null && existingFee.id != feeId) {
          return null; // Academic year already exists
        }
        updateData['academic_year'] = academicYear;
      }
      if (amount != null) updateData['amount'] = amount;
      if (status != null) {
        updateData['status'] = status;
        
        // If setting this fee as active, deactivate all others
        if (status.toUpperCase() == 'ACTIVE') {
          await _deactivateAllFees(excludeId: feeId);
        }
      }
      if (description != null) updateData['description'] = description;
      
      final result = await db.update(
        'fees',
        updateData,
        where: 'id = ?',
        whereArgs: [feeId],
      );
      
      if (result > 0) {
        // Return updated fee
        final updatedFees = await db.query(
          'fees',
          where: 'id = ?',
          whereArgs: [feeId],
        );
        
        if (updatedFees.isNotEmpty) {
          return Fee.fromMap(updatedFees.first);
        }
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to update fee: $e');
    }
  }

  /// Delete fee
  Future<bool> deleteFee(int feeId) async {
    try {
      final db = await _databaseHelper.database;
      
      // Check if fee is active
      final fee = await getFeeById(feeId);
      if (fee != null && fee.isActive) {
        return false; // Cannot delete active fee
      }
      
      final result = await db.delete(
        'fees',
        where: 'id = ?',
        whereArgs: [feeId],
      );
      
      return result > 0;
    } catch (e) {
      throw Exception('Failed to delete fee: $e');
    }
  }

  /// Get all fees
  Future<List<Fee>> getAllFees() async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'fees',
        orderBy: 'created_at DESC',
      );
      
      return List.generate(maps.length, (i) {
        return Fee.fromMap(maps[i]);
      });
    } catch (e) {
      throw Exception('Failed to get all fees: $e');
    }
  }

  /// Get fee by ID
  Future<Fee?> getFeeById(int feeId) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'fees',
        where: 'id = ?',
        whereArgs: [feeId],
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        return Fee.fromMap(maps.first);
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to get fee by ID: $e');
    }
  }

  /// Get fee by academic year
  Future<Fee?> getFeeByAcademicYear(String academicYear) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'fees',
        where: 'academic_year = ?',
        whereArgs: [academicYear],
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        return Fee.fromMap(maps.first);
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to get fee by academic year: $e');
    }
  }

  /// Get active fee
  Future<Fee?> getActiveFee() async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'fees',
        where: 'status = ?',
        whereArgs: ['ACTIVE'],
        limit: 1,
        orderBy: 'created_at DESC',
      );
      
      if (maps.isNotEmpty) {
        return Fee.fromMap(maps.first);
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to get active fee: $e');
    }
  }

  /// Activate fee (set as active and deactivate others)
  Future<bool> activateFee(int feeId) async {
    try {
      final db = await _databaseHelper.database;
      
      // First, deactivate all fees
      await _deactivateAllFees();
      
      // Then activate the specified fee
      final result = await db.update(
        'fees',
        {
          'status': 'ACTIVE',
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [feeId],
      );
      
      return result > 0;
    } catch (e) {
      throw Exception('Failed to activate fee: $e');
    }
  }

  /// Deactivate all fees
  Future<void> _deactivateAllFees({int? excludeId}) async {
    try {
      final db = await _databaseHelper.database;
      
      String whereClause = 'status = ?';
      List<dynamic> whereArgs = ['ACTIVE'];
      
      if (excludeId != null) {
        whereClause += ' AND id != ?';
        whereArgs.add(excludeId);
      }
      
      await db.update(
        'fees',
        {
          'status': 'INACTIVE',
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: whereClause,
        whereArgs: whereArgs,
      );
    } catch (e) {
      throw Exception('Failed to deactivate fees: $e');
    }
  }

  /// Search fees by academic year or amount
  Future<List<Fee>> searchFees({
    String? academicYear,
    double? minAmount,
    double? maxAmount,
    String? status,
  }) async {
    try {
      final db = await _databaseHelper.database;
      
      String whereClause = '';
      List<dynamic> whereArgs = [];
      
      if (academicYear != null && academicYear.isNotEmpty) {
        whereClause += 'academic_year LIKE ?';
        whereArgs.add('%$academicYear%');
      }
      
      if (minAmount != null) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'amount >= ?';
        whereArgs.add(minAmount);
      }
      
      if (maxAmount != null) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'amount <= ?';
        whereArgs.add(maxAmount);
      }
      
      if (status != null && status.isNotEmpty) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'status = ?';
        whereArgs.add(status);
      }
      
      final List<Map<String, dynamic>> maps = await db.query(
        'fees',
        where: whereClause.isNotEmpty ? whereClause : null,
        whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
        orderBy: 'created_at DESC',
      );
      
      return List.generate(maps.length, (i) {
        return Fee.fromMap(maps[i]);
      });
    } catch (e) {
      throw Exception('Failed to search fees: $e');
    }
  }

  /// Get fee count by status
  Future<Map<String, int>> getFeeCountByStatus() async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT status, COUNT(*) as count
        FROM fees
        GROUP BY status
      ''');
      
      final Map<String, int> result = {};
      for (final map in maps) {
        result[map['status'] as String] = map['count'] as int;
      }
      
      return result;
    } catch (e) {
      throw Exception('Failed to get fee count by status: $e');
    }
  }

  /// Get total fee count
  Future<int> getTotalFeeCount() async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM fees');
      
      return result.first['count'] as int;
    } catch (e) {
      throw Exception('Failed to get total fee count: $e');
    }
  }
}
