import 'package:flutter/material.dart';

// App Colors
class AppColors {
  static const Color primary = Color(0xFF6C63FF);
  static const Color secondary = Color(0xFF4CAF50);
  static const Color accent = Color(0xFFFF6B6B);
  static const Color background = Color(0xFFF5F7FA);
  static const Color cardBackground = Colors.white;
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color pillColor = Color(0xFF6C63FF);
  static const Color syrupColor = Color(0xFFFF9FF3);
  static const Color injectionColor = Color(0xFFFF6B6B);
  static const Color dropsColor = Color(0xFF54A0FF);
}

// Medicine Types
enum MedicineType { tablet, syrup, injection, drops }

extension MedicineTypeExtension on MedicineType {
  String get emoji {
    switch (this) {
      case MedicineType.tablet:
        return '💊';
      case MedicineType.syrup:
        return '🧴';
      case MedicineType.injection:
        return '💉';
      case MedicineType.drops:
        return '👁️';
    }
  }

  String get name {
    switch (this) {
      case MedicineType.tablet:
        return 'Tablet';
      case MedicineType.syrup:
        return 'Syrup';
      case MedicineType.injection:
        return 'Injection';
      case MedicineType.drops:
        return 'Drops';
    }
  }

  Color get color {
    switch (this) {
      case MedicineType.tablet:
        return AppColors.pillColor;
      case MedicineType.syrup:
        return AppColors.syrupColor;
      case MedicineType.injection:
        return AppColors.injectionColor;
      case MedicineType.drops:
        return AppColors.dropsColor;
    }
  }
}

// Health Quotes
class HealthQuotes {
  static const List<String> quotes = [
    "Your health is your wealth. 💰",
    "Small pills, big health. 💊",
    "The greatest wealth is health. 🌟",
    "Take care of your body. It's the only place you have to live. 🏡",
    "Health is not valued till sickness comes. 🌈",
    "An apple a day keeps the doctor away. 🍎",
    "Prevention is better than cure. 🛡️",
    "Good health is not something we can buy. 💚",
    "Your body hears everything your mind says. 🧠",
    "Stay healthy, stay happy! 😊",
  ];

  static String getRandomQuote() {
    return quotes[DateTime.now().millisecond % quotes.length];
  }
}

// App Text Styles
class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    color: AppColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: AppColors.textSecondary,
  );

  static const TextStyle quote = TextStyle(
    fontSize: 16,
    fontStyle: FontStyle.italic,
    color: AppColors.textSecondary,
  );
}
