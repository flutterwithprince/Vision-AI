import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:pyvision_ai/analysis_response.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';
  static const String analyzeEndpoint = '$baseUrl/api/analyze';

  static Future<AnalysisResponse> analyzeCode(String code) async {
    try {
      final request = AnalysisRequest(code: code);

      final response = await http
          .post(
            Uri.parse(analyzeEndpoint),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode(request.toJson()),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw Exception('Request timeout'),
          );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return AnalysisResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to analyze code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error analyzing code: $e');
    }
  }
}
