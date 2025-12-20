import '../utils/constants.dart';

class MedicineInfo {
  final List<String> advantages;
  final List<String> disadvantages;
  final List<String> alternatives;
  final String generalInfo;

  MedicineInfo({
    this.advantages = const [],
    this.disadvantages = const [],
    this.alternatives = const [],
    this.generalInfo = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'advantages': advantages,
      'disadvantages': disadvantages,
      'alternatives': alternatives,
      'generalInfo': generalInfo,
    };
  }

  factory MedicineInfo.fromJson(Map<String, dynamic> json) {
    return MedicineInfo(
      advantages: List<String>.from(json['advantages'] ?? []),
      disadvantages: List<String>.from(json['disadvantages'] ?? []),
      alternatives: List<String>.from(json['alternatives'] ?? []),
      generalInfo: json['generalInfo'] ?? '',
    );
  }
}

class Medicine {
  final String id;
  final String name;
  final String dosage;
  final String time;
  final MedicineType type;
  final bool isActive;
  final DateTime createdAt;
  final MedicineInfo? medicineInfo;

  Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    required this.time,
    required this.type,
    this.isActive = true,
    DateTime? createdAt,
    this.medicineInfo,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert Medicine to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'time': time,
      'type': type.index,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'medicineInfo': medicineInfo?.toJson(),
    };
  }

  // Create Medicine from JSON
  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'],
      name: json['name'],
      dosage: json['dosage'],
      time: json['time'],
      type: MedicineType.values[json['type']],
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
      medicineInfo: json['medicineInfo'] != null
          ? MedicineInfo.fromJson(json['medicineInfo'])
          : null,
    );
  }

  // Create a copy with updated fields
  Medicine copyWith({
    String? id,
    String? name,
    String? dosage,
    String? time,
    MedicineType? type,
    bool? isActive,
    DateTime? createdAt,
    MedicineInfo? medicineInfo,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      time: time ?? this.time,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      medicineInfo: medicineInfo ?? this.medicineInfo,
    );
  }

  @override
  String toString() {
    return 'Medicine(id: $id, name: $name, dosage: $dosage, time: $time, type: ${type.name})';
  }
}
