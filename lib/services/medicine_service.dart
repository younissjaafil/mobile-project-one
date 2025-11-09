import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medicine.dart';

class MedicineService {
  static const String _medicinesKey = 'medicines';
  static MedicineService? _instance;
  SharedPreferences? _prefs;

  MedicineService._();

  static Future<MedicineService> getInstance() async {
    _instance ??= MedicineService._();
    _instance!._prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  // Save all medicines
  Future<bool> saveMedicines(List<Medicine> medicines) async {
    try {
      final jsonList = medicines.map((m) => m.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      return await _prefs!.setString(_medicinesKey, jsonString);
    } catch (e) {
      print('Error saving medicines: $e');
      return false;
    }
  }

  // Get all medicines
  Future<List<Medicine>> getMedicines() async {
    try {
      final jsonString = _prefs!.getString(_medicinesKey);
      if (jsonString == null) return [];

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => Medicine.fromJson(json)).toList();
    } catch (e) {
      print('Error getting medicines: $e');
      return [];
    }
  }

  // Add a new medicine
  Future<bool> addMedicine(Medicine medicine) async {
    final medicines = await getMedicines();
    medicines.add(medicine);
    return await saveMedicines(medicines);
  }

  // Update medicine
  Future<bool> updateMedicine(String id, Medicine updatedMedicine) async {
    final medicines = await getMedicines();
    final index = medicines.indexWhere((m) => m.id == id);
    if (index != -1) {
      medicines[index] = updatedMedicine;
      return await saveMedicines(medicines);
    }
    return false;
  }

  // Delete medicine
  Future<bool> deleteMedicine(String id) async {
    final medicines = await getMedicines();
    medicines.removeWhere((m) => m.id == id);
    return await saveMedicines(medicines);
  }

  // Toggle medicine active status
  Future<bool> toggleMedicineStatus(String id) async {
    final medicines = await getMedicines();
    final index = medicines.indexWhere((m) => m.id == id);
    if (index != -1) {
      medicines[index] = medicines[index].copyWith(
        isActive: !medicines[index].isActive,
      );
      return await saveMedicines(medicines);
    }
    return false;
  }

  // Clear all medicines
  Future<bool> clearAllMedicines() async {
    return await _prefs!.remove(_medicinesKey);
  }

  // Get active medicines only
  Future<List<Medicine>> getActiveMedicines() async {
    final medicines = await getMedicines();
    return medicines.where((m) => m.isActive).toList();
  }
}
