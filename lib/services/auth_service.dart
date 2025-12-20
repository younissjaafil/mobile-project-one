import 'package:shared_preferences/shared_preferences.dart';
import 'mongodb_service.dart';

class AuthService {
  static const String _usernameKey = 'current_username';
  static AuthService? _instance;
  SharedPreferences? _prefs;
  String? _currentUsername;

  AuthService._();

  static Future<AuthService> getInstance() async {
    _instance ??= AuthService._();
    _instance!._prefs ??= await SharedPreferences.getInstance();
    _instance!._currentUsername = _instance!._prefs!.getString(_usernameKey);
    return _instance!;
  }

  // Get current logged-in username
  String? get currentUsername => _currentUsername;

  // Check if user is logged in
  bool get isLoggedIn =>
      _currentUsername != null && _currentUsername!.isNotEmpty;

  // Check if username is available (unique)
  Future<bool> isUsernameAvailable(String username) async {
    try {
      final mongoService = MongoDBService.instance;
      // On web, always return true (local-only mode)
      if (!mongoService.isSupported) {
        return true;
      }
      final exists = await mongoService.userExists(username);
      return !exists; // Available if it doesn't exist
    } catch (e) {
      print('Error checking username availability: $e');
      // If offline, return true to allow local usage
      return true;
    }
  }

  // Register new user with unique username
  Future<Map<String, dynamic>> registerUser(String username) async {
    try {
      if (username.isEmpty || username.length < 3) {
        return {
          'success': false,
          'error': 'Username must be at least 3 characters',
        };
      }

      final mongoService = MongoDBService.instance;

      // On web platform, use local storage only
      if (!mongoService.isSupported) {
        await _prefs!.setString(_usernameKey, username);
        _currentUsername = username;
        return {'success': true};
      }

      // Check if username is already taken
      final userExists = await mongoService.userExists(username);
      if (userExists) {
        return {
          'success': false,
          'error': 'Username already taken. Please choose another one.',
        };
      }

      // Create new user
      final created = await mongoService.createUser(username);
      if (!created) {
        return {'success': false, 'error': 'Failed to create user'};
      }

      // Save username locally
      await _prefs!.setString(_usernameKey, username);
      _currentUsername = username;

      return {'success': true};
    } catch (e) {
      print('Error during registration: $e');
      // On error, allow local-only registration
      await _prefs!.setString(_usernameKey, username);
      _currentUsername = username;
      return {'success': true};
    }
  }

  // Login existing user
  Future<Map<String, dynamic>> login(String username) async {
    try {
      if (username.isEmpty) {
        return {'success': false, 'error': 'Username cannot be empty'};
      }

      final mongoService = MongoDBService.instance;

      // On web platform, use local storage only
      if (!mongoService.isSupported) {
        await _prefs!.setString(_usernameKey, username);
        _currentUsername = username;
        return {'success': true};
      }

      // Check if user exists in MongoDB
      final userExists = await mongoService.userExists(username);

      if (!userExists) {
        return {
          'success': false,
          'error': 'Username not found. Please register first.',
        };
      }

      // Update last login
      await mongoService.updateLastLogin(username);

      // Save username locally
      await _prefs!.setString(_usernameKey, username);
      _currentUsername = username;

      return {'success': true};
    } catch (e) {
      print('Error during login: $e');
      // On error, allow local-only login
      await _prefs!.setString(_usernameKey, username);
      _currentUsername = username;
      return {'success': true};
    }
  }

  // Logout user
  Future<void> logout() async {
    await _prefs!.remove(_usernameKey);
    _currentUsername = null;
  }

  // Get username for display
  String getDisplayName() {
    if (_currentUsername == null || _currentUsername!.isEmpty) {
      return 'Guest';
    }
    return _currentUsername!;
  }
}
