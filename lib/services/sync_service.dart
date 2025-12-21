import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/medicine.dart';
import 'mongodb_service.dart';
import 'auth_service.dart';

class SyncService {
  static const String _pendingSyncKey = 'pending_sync';
  static const String _lastSyncKey = 'last_sync';
  static const String _userMedicinesPrefix = 'user_medicines_';
  static SyncService? _instance;
  SharedPreferences? _prefs;

  SyncService._();

  static Future<SyncService> getInstance() async {
    _instance ??= SyncService._();
    _instance!._prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  // Check if we have internet connection by trying to connect to MongoDB
  Future<bool> isOnline() async {
    try {
      final mongoService = MongoDBService.instance;

      // On web, check if backend API is available
      if (kIsWeb) {
        return await mongoService.isWebApiAvailable;
      }

      // On native, check mongo_dart connection
      final db = await mongoService.database;
      return db != null && db.isConnected;
    } catch (e) {
      print('isOnline check failed: $e');
      return false;
    }
  }

  // Add medicine to pending sync queue
  Future<void> addToPendingSync(Medicine medicine, String action) async {
    try {
      final pendingList = await _getPendingSync();
      pendingList.add({
        'action': action, // 'add', 'update', 'delete'
        'medicine': medicine.toJson(),
        'timestamp': DateTime.now().toIso8601String(),
      });
      await _savePendingSync(pendingList);
    } catch (e) {
      print('Error adding to pending sync: $e');
    }
  }

  // Get pending sync items
  Future<List<Map<String, dynamic>>> _getPendingSync() async {
    try {
      final jsonString = _prefs!.getString(_pendingSyncKey);
      if (jsonString == null) return [];

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      print('Error getting pending sync: $e');
      return [];
    }
  }

  // Save pending sync items
  Future<void> _savePendingSync(List<Map<String, dynamic>> items) async {
    try {
      final jsonString = jsonEncode(items);
      await _prefs!.setString(_pendingSyncKey, jsonString);
    } catch (e) {
      print('Error saving pending sync: $e');
    }
  }

  // Clear pending sync
  Future<void> _clearPendingSync() async {
    await _prefs!.remove(_pendingSyncKey);
  }

  // Sync local data to cloud
  Future<Map<String, dynamic>> syncToCloud() async {
    try {
      final mongoService = MongoDBService.instance;

      if (!await isOnline()) {
        final message = kIsWeb
            ? 'Backend server not available. Please start the server at http://localhost:3000'
            : 'No internet connection';
        return {'success': false, 'error': message, 'synced': 0};
      }

      final authService = await AuthService.getInstance();
      final username = authService.currentUsername;
      if (username == null) {
        return {'success': false, 'error': 'No user logged in', 'synced': 0};
      }

      final pendingList = await _getPendingSync();

      if (pendingList.isEmpty) {
        return {'success': true, 'message': 'Nothing to sync', 'synced': 0};
      }

      int syncedCount = 0;
      for (var item in pendingList) {
        try {
          final action = item['action'];
          final medicineData = item['medicine'];

          switch (action) {
            case 'add':
              await mongoService.saveMedicine(username, medicineData);
              syncedCount++;
              break;
            case 'update':
              await mongoService.updateMedicine(
                medicineData['id'],
                medicineData,
              );
              syncedCount++;
              break;
            case 'delete':
              await mongoService.deleteMedicine(medicineData['id']);
              syncedCount++;
              break;
          }
        } catch (e) {
          print('Error syncing item: $e');
        }
      }

      // Clear pending sync after successful sync
      await _clearPendingSync();
      await _prefs!.setString(_lastSyncKey, DateTime.now().toIso8601String());

      return {
        'success': true,
        'message': 'Successfully synced $syncedCount items',
        'synced': syncedCount,
      };
    } catch (e) {
      print('Error during sync: $e');
      return {
        'success': false,
        'error': 'Sync failed: ${e.toString()}',
        'synced': 0,
      };
    }
  }

  // Sync cloud data to local
  Future<Map<String, dynamic>> syncFromCloud() async {
    try {
      final mongoService = MongoDBService.instance;

      if (!await isOnline()) {
        final message = kIsWeb
            ? 'Backend server not available. Please start the server at http://localhost:3000'
            : 'No internet connection';
        return {'success': false, 'error': message, 'synced': 0};
      }

      final authService = await AuthService.getInstance();
      final username = authService.currentUsername;
      if (username == null) {
        return {'success': false, 'error': 'No user logged in', 'synced': 0};
      }

      final medicines = await mongoService.getMedicines(username);

      // Save to local storage
      final jsonString = jsonEncode(medicines);
      await _prefs!.setString('$_userMedicinesPrefix$username', jsonString);
      await _prefs!.setString(_lastSyncKey, DateTime.now().toIso8601String());

      return {
        'success': true,
        'message': 'Successfully synced ${medicines.length} items from cloud',
        'synced': medicines.length,
      };
    } catch (e) {
      print('Error syncing from cloud: $e');
      return {
        'success': false,
        'error': 'Sync failed: ${e.toString()}',
        'synced': 0,
      };
    }
  }

  // Full bi-directional sync
  Future<Map<String, dynamic>> fullSync() async {
    try {
      // First sync pending local changes to cloud
      final uploadResult = await syncToCloud();

      // Then sync cloud data to local
      final downloadResult = await syncFromCloud();

      return {
        'success': uploadResult['success'] && downloadResult['success'],
        'uploaded': uploadResult['synced'],
        'downloaded': downloadResult['synced'],
        'message': 'Sync completed',
        'error': uploadResult['error'] ?? downloadResult['error'],
      };
    } catch (e) {
      print('Error during full sync: $e');
      return {'success': false, 'error': 'Sync failed: ${e.toString()}'};
    }
  }

  // Get last sync time
  String? getLastSyncTime() {
    return _prefs!.getString(_lastSyncKey);
  }

  // Check if sync is needed
  Future<bool> needsSync() async {
    final pendingList = await _getPendingSync();
    return pendingList.isNotEmpty;
  }
}
