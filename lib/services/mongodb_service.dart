import 'package:mongo_dart/mongo_dart.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'http_mongodb_service.dart';

class MongoDBService {
  static MongoDBService? _instance;
  static Db? _db;
  static bool _isConnecting = false;
  static HttpMongoDBService? _httpService;

  MongoDBService._();

  static MongoDBService get instance {
    _instance ??= MongoDBService._();
    if (kIsWeb) {
      _httpService ??= HttpMongoDBService();
    }
    return _instance!;
  }

  // Check if MongoDB is supported on current platform
  bool get isSupported => !kIsWeb;

  // Check if web API is available
  Future<bool> get isWebApiAvailable async {
    if (!kIsWeb || _httpService == null) return false;
    return await _httpService!.isServerAvailable();
  }

  Future<Db?> get database async {
    // Return null immediately on web platform
    if (!isSupported) {
      return null;
    }

    if (_db != null && _db!.isConnected) {
      return _db;
    }

    if (_isConnecting) {
      // Wait for the connection to complete
      while (_isConnecting) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
      return _db;
    }

    await connect();
    return _db;
  }

  Future<void> connect() async {
    // Skip connection on web platform silently
    if (!isSupported) {
      return;
    }

    if (_db != null && _db!.isConnected) {
      return;
    }

    if (_isConnecting) {
      return;
    }

    _isConnecting = true;

    try {
      final mongoUrl = dotenv.env['MONGODB'];
      if (mongoUrl == null || mongoUrl.isEmpty) {
        throw Exception('MongoDB URL not found in environment variables');
      }

      _db = await Db.create(mongoUrl);
      await _db!.open();

      print('✅ Connected to MongoDB successfully');
      _isConnecting = false;
    } catch (e) {
      _isConnecting = false;
      // Only log errors on supported platforms
      if (isSupported) {
        print('❌ Error connecting to MongoDB: $e');
      }
      // Don't rethrow on web, let it fail silently
      if (isSupported) {
        rethrow;
      }
    }
  }

  Future<void> disconnect() async {
    if (_db != null && _db!.isConnected) {
      await _db!.close();
      _db = null;
      print('Disconnected from MongoDB');
    }
  }

  // Get users collection
  Future<DbCollection?> getUsersCollection() async {
    final db = await database;
    return db?.collection('users');
  }

  // Get medicines collection
  Future<DbCollection?> getMedicinesCollection() async {
    final db = await database;
    return db?.collection('medicines');
  }

  // Check if user exists
  Future<bool> userExists(String username) async {
    // Use HTTP service on web
    if (kIsWeb && _httpService != null) {
      return await _httpService!.userExists(username);
    }

    try {
      final collection = await getUsersCollection();
      if (collection == null) return false;

      final user = await collection.findOne(where.eq('username', username));
      return user != null;
    } catch (e) {
      print('Error checking user: $e');
      return false;
    }
  }

  // Create new user
  Future<bool> createUser(String username) async {
    // Use HTTP service on web
    if (kIsWeb && _httpService != null) {
      return await _httpService!.createUser(username);
    }

    try {
      final collection = await getUsersCollection();
      if (collection == null) return false;

      await collection.insert({
        'username': username,
        'createdAt': DateTime.now().toIso8601String(),
        'lastLogin': DateTime.now().toIso8601String(),
      });

      return true;
    } catch (e) {
      print('Error creating user: $e');
      return false;
    }
  }

  // Update last login
  Future<void> updateLastLogin(String username) async {
    // Use HTTP service on web
    if (kIsWeb && _httpService != null) {
      await _httpService!.updateLastLogin(username);
      return;
    }

    try {
      final collection = await getUsersCollection();
      if (collection == null) return;

      await collection.update(
        where.eq('username', username),
        modify.set('lastLogin', DateTime.now().toIso8601String()),
      );
    } catch (e) {
      print('Error updating last login: $e');
    }
  }

  // Save medicine for user
  Future<bool> saveMedicine(
    String username,
    Map<String, dynamic> medicineData,
  ) async {
    // Use HTTP service on web
    if (kIsWeb && _httpService != null) {
      return await _httpService!.saveMedicine(username, medicineData);
    }

    try {
      final collection = await getMedicinesCollection();
      if (collection == null) return false;

      medicineData['username'] = username;
      medicineData['createdAt'] =
          medicineData['createdAt'] ?? DateTime.now().toIso8601String();

      await collection.insert(medicineData);
      return true;
    } catch (e) {
      print('Error saving medicine: $e');
      return false;
    }
  }

  // Get all medicines for user
  Future<List<Map<String, dynamic>>> getMedicines(String username) async {
    // Use HTTP service on web
    if (kIsWeb && _httpService != null) {
      return await _httpService!.getMedicines(username);
    }

    try {
      final collection = await getMedicinesCollection();
      if (collection == null) return [];

      final medicines = await collection
          .find(where.eq('username', username))
          .toList();
      return medicines;
    } catch (e) {
      print('Error getting medicines: $e');
      return [];
    }
  }

  // Update medicine
  Future<bool> updateMedicine(
    String medicineId,
    Map<String, dynamic> updates,
  ) async {
    // Use HTTP service on web
    if (kIsWeb && _httpService != null) {
      return await _httpService!.updateMedicine(medicineId, updates);
    }

    try {
      final collection = await getMedicinesCollection();
      if (collection == null) return false;

      await collection.update(
        where.eq('id', medicineId),
        modify.set('isActive', updates['isActive']),
      );
      return true;
    } catch (e) {
      print('Error updating medicine: $e');
      return false;
    }
  }

  // Delete medicine
  Future<bool> deleteMedicine(String medicineId) async {
    // Use HTTP service on web
    if (kIsWeb && _httpService != null) {
      return await _httpService!.deleteMedicine(medicineId);
    }

    try {
      final collection = await getMedicinesCollection();
      if (collection == null) return false;

      await collection.remove(where.eq('id', medicineId));
      return true;
    } catch (e) {
      print('Error deleting medicine: $e');
      return false;
    }
  }
}
