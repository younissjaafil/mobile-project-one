import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medicine.dart';
import 'mongodb_service.dart';
import 'auth_service.dart';
import 'sync_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class MedicineService {
  static const String _medicinesKey = 'medicines';
  static const String _userMedicinesPrefix = 'user_medicines_';
  static MedicineService? _instance;
  SharedPreferences? _prefs;
  final _mongoService = MongoDBService.instance;

  MedicineService._();

  static Future<MedicineService> getInstance() async {
    _instance ??= MedicineService._();
    _instance!._prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  Future<String?> _getCurrentUsername() async {
    final authService = await AuthService.getInstance();
    return authService.currentUsername;
  }

  String _getUserMedicinesKey(String username) {
    return '$_userMedicinesPrefix$username';
  }

  // Check if online
  Future<bool> _isOnline() async {
    try {
      // On web, MongoDB direct connections are not supported.
      // Use the backend API availability instead.
      if (kIsWeb) {
        return await _mongoService.isWebApiAvailable;
      }

      final db = await _mongoService.database;
      return db != null && db.isConnected;
    } catch (e) {
      return false;
    }
  }

  // Save medicines locally for specific user
  Future<bool> _saveMedicinesLocally(
    String username,
    List<Medicine> medicines,
  ) async {
    try {
      final jsonList = medicines.map((m) => m.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      return await _prefs!.setString(
        _getUserMedicinesKey(username),
        jsonString,
      );
    } catch (e) {
      print('Error saving medicines locally: $e');
      return false;
    }
  }

  // Get medicines locally for specific user
  Future<List<Medicine>> _getMedicinesLocally(String username) async {
    try {
      final jsonString = _prefs!.getString(_getUserMedicinesKey(username));
      if (jsonString == null) return [];

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => Medicine.fromJson(json)).toList();
    } catch (e) {
      print('Error getting medicines locally: $e');
      return [];
    }
  }

  // Get all medicines with sync
  Future<List<Medicine>> getMedicines() async {
    try {
      final username = await _getCurrentUsername();
      if (username == null) {
        return [];
      }

      final isOnline = await _isOnline();

      if (isOnline) {
        // Try to get from MongoDB
        try {
          final medicinesData = await _mongoService.getMedicines(username);
          final medicines = medicinesData
              .map((data) => Medicine.fromJson(data))
              .toList();

          // Save to local storage
          await _saveMedicinesLocally(username, medicines);
          return medicines;
        } catch (e) {
          print('Error getting from MongoDB, using local: $e');
          // Fall back to local if MongoDB fails
          return await _getMedicinesLocally(username);
        }
      } else {
        // Offline: use local storage
        return await _getMedicinesLocally(username);
      }
    } catch (e) {
      print('Error getting medicines: $e');
      return [];
    }
  }

  // Add a new medicine
  Future<bool> addMedicine(Medicine medicine) async {
    try {
      final username = await _getCurrentUsername();
      if (username == null) {
        return false;
      }

      final isOnline = await _isOnline();

      // Save locally first
      final localMedicines = await _getMedicinesLocally(username);
      localMedicines.add(medicine);
      await _saveMedicinesLocally(username, localMedicines);

      if (isOnline) {
        // Try to save to MongoDB
        try {
          return await _mongoService.saveMedicine(username, medicine.toJson());
        } catch (e) {
          print('Failed to save to cloud, queued for sync: $e');
          // Add to sync queue
          final syncService = await SyncService.getInstance();
          await syncService.addToPendingSync(medicine, 'add');
          return true;
        }
      } else {
        // Offline: add to sync queue
        final syncService = await SyncService.getInstance();
        await syncService.addToPendingSync(medicine, 'add');
        return true;
      }
    } catch (e) {
      print('Error adding medicine: $e');
      return false;
    }
  }

  // Update medicine
  Future<bool> updateMedicine(String id, Medicine updatedMedicine) async {
    try {
      final username = await _getCurrentUsername();
      if (username == null) {
        return false;
      }

      final isOnline = await _isOnline();

      // Update locally first
      final localMedicines = await _getMedicinesLocally(username);
      final index = localMedicines.indexWhere((m) => m.id == id);
      if (index != -1) {
        localMedicines[index] = updatedMedicine;
        await _saveMedicinesLocally(username, localMedicines);
      }

      if (isOnline) {
        // Try to update in MongoDB
        try {
          return await _mongoService.updateMedicine(
            id,
            updatedMedicine.toJson(),
          );
        } catch (e) {
          print('Failed to update in cloud, queued for sync: $e');
          final syncService = await SyncService.getInstance();
          await syncService.addToPendingSync(updatedMedicine, 'update');
          return true;
        }
      } else {
        // Offline: add to sync queue
        final syncService = await SyncService.getInstance();
        await syncService.addToPendingSync(updatedMedicine, 'update');
        return true;
      }
    } catch (e) {
      print('Error updating medicine: $e');
      return false;
    }
  }

  // Delete medicine
  Future<bool> deleteMedicine(String id) async {
    try {
      final username = await _getCurrentUsername();
      if (username == null) {
        return false;
      }

      final isOnline = await _isOnline();

      // Delete locally first
      final localMedicines = await _getMedicinesLocally(username);
      final medicineToDelete = localMedicines.firstWhere((m) => m.id == id);
      localMedicines.removeWhere((m) => m.id == id);
      await _saveMedicinesLocally(username, localMedicines);

      if (isOnline) {
        // Try to delete from MongoDB
        try {
          return await _mongoService.deleteMedicine(id);
        } catch (e) {
          print('Failed to delete from cloud, queued for sync: $e');
          final syncService = await SyncService.getInstance();
          await syncService.addToPendingSync(medicineToDelete, 'delete');
          return true;
        }
      } else {
        // Offline: add to sync queue
        final syncService = await SyncService.getInstance();
        await syncService.addToPendingSync(medicineToDelete, 'delete');
        return true;
      }
    } catch (e) {
      print('Error deleting medicine: $e');
      return false;
    }
  }

  // Toggle medicine active status
  Future<bool> toggleMedicineStatus(String id) async {
    try {
      final medicines = await getMedicines();
      final index = medicines.indexWhere((m) => m.id == id);
      if (index != -1) {
        final updatedMedicine = medicines[index].copyWith(
          isActive: !medicines[index].isActive,
        );
        return await updateMedicine(id, updatedMedicine);
      }
      return false;
    } catch (e) {
      print('Error toggling medicine status: $e');
      return false;
    }
  }

  // Clear all medicines
  Future<bool> clearAllMedicines() async {
    try {
      final username = await _getCurrentUsername();
      if (username == null) {
        return false;
      }

      final isOnline = await _isOnline();

      // Clear locally
      await _prefs!.remove(_getUserMedicinesKey(username));

      if (isOnline) {
        // Clear from MongoDB
        try {
          final medicines = await _mongoService.getMedicines(username);
          for (var medicine in medicines) {
            await _mongoService.deleteMedicine(medicine['id']);
          }
        } catch (e) {
          print('Error clearing from cloud: $e');
        }
      }

      return true;
    } catch (e) {
      print('Error clearing medicines: $e');
      return false;
    }
  }

  // Get active medicines only
  Future<List<Medicine>> getActiveMedicines() async {
    final medicines = await getMedicines();
    return medicines.where((m) => m.isActive).toList();
  }

  // Sync data with cloud
  Future<Map<String, dynamic>> syncWithCloud() async {
    final syncService = await SyncService.getInstance();
    return await syncService.fullSync();
  }
}
