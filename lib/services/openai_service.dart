import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'http_mongodb_service.dart';

class OpenAIMedicineInfo {
  final String medicineName;
  final List<String> advantages;
  final List<String> disadvantages;
  final List<String> alternatives;
  final String generalInfo;

  OpenAIMedicineInfo({
    required this.medicineName,
    required this.advantages,
    required this.disadvantages,
    required this.alternatives,
    required this.generalInfo,
  });

  factory OpenAIMedicineInfo.fromJson(Map<String, dynamic> json) {
    return OpenAIMedicineInfo(
      medicineName: json['medicineName'] ?? '',
      advantages: List<String>.from(json['advantages'] ?? []),
      disadvantages: List<String>.from(json['disadvantages'] ?? []),
      alternatives: List<String>.from(json['alternatives'] ?? []),
      generalInfo: json['generalInfo'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medicineName': medicineName,
      'advantages': advantages,
      'disadvantages': disadvantages,
      'alternatives': alternatives,
      'generalInfo': generalInfo,
    };
  }
}

class OpenAIService {
  static final OpenAIService _instance = OpenAIService._internal();
  factory OpenAIService() => _instance;
  OpenAIService._internal();

  String? _apiKey;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await dotenv.load(fileName: ".env");
      _apiKey = dotenv.env['OPENAI_API_KEY'];
      _isInitialized = true;
    } catch (e) {
      print('Error loading .env file: $e');
    }
  }

  Future<OpenAIMedicineInfo?> getMedicineInfo(String medicineName) async {
    if (!_isInitialized) {
      await initialize();
    }

    // Preferred path for "live": call our backend so the OpenAI key is not shipped in the app.
    // Fallback to direct OpenAI call only when a client key is explicitly provided.
    if (_apiKey == null || _apiKey!.isEmpty) {
      try {
        final uri = Uri.parse(
          '${HttpMongoDBService.baseUrl}/medicine-info?name=${Uri.encodeQueryComponent(medicineName)}',
        );
        final response = await http
            .get(uri)
            .timeout(const Duration(seconds: 15));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          return OpenAIMedicineInfo.fromJson(Map<String, dynamic>.from(data));
        }

        print(
          'Backend medicine-info failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      } catch (e) {
        print('Error calling backend medicine-info: $e');
        return null;
      }
    }

    try {
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'messages': [
            {
              'role': 'system',
              'content':
                  '''You are a medical information assistant. Provide accurate information about medicines in JSON format.
Return ONLY valid JSON with this exact structure:
{
  "medicineName": "name of the medicine",
  "advantages": ["advantage 1", "advantage 2", "advantage 3"],
  "disadvantages": ["disadvantage 1", "disadvantage 2", "disadvantage 3"],
  "alternatives": ["alternative medicine 1", "alternative medicine 2", "alternative medicine 3"],
  "generalInfo": "brief description of what the medicine is used for"
}''',
            },
            {
              'role': 'user',
              'content':
                  '''Provide information about the medicine: $medicineName
Include:
- Advantages (benefits, uses)
- Disadvantages (side effects, precautions)
- Alternative medicines (الطب البديل / natural alternatives or substitute medicines)
- General information about the medicine

Return only valid JSON format.''',
            },
          ],
          'temperature': 0.7,
          'max_tokens': 800,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];

        // Clean up the response to extract JSON
        String cleanedContent = content.trim();
        if (cleanedContent.startsWith('```json')) {
          cleanedContent = cleanedContent.substring(7);
        }
        if (cleanedContent.startsWith('```')) {
          cleanedContent = cleanedContent.substring(3);
        }
        if (cleanedContent.endsWith('```')) {
          cleanedContent = cleanedContent.substring(
            0,
            cleanedContent.length - 3,
          );
        }
        cleanedContent = cleanedContent.trim();

        final medicineData = jsonDecode(cleanedContent);
        return OpenAIMedicineInfo.fromJson(medicineData);
      } else {
        print('Error: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to fetch medicine information');
      }
    } catch (e) {
      print('Error fetching medicine info: $e');
      return null;
    }
  }
}
