import 'package:flutter/material.dart';
import 'package:pyvision_ai/analysis_response.dart';
import 'package:pyvision_ai/api_service.dart';

class AnalysisProvider extends ChangeNotifier {
  AnalysisResponse? _response;
  bool _isLoading = false;
  String? _error;
  String _currentCode = '';

  AnalysisResponse? get response => _response;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentCode => _currentCode;

  void setCurrentCode(String code) {
    _currentCode = code;
    notifyListeners();
  }

  Future<void> analyzeCode(String code) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _response = await ApiService.analyzeCode(code);
      _currentCode = code;
      _error = null;
    } catch (e) {
      _error = e.toString();
      _response = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void reset() {
    _response = null;
    _error = null;
    _isLoading = false;
    _currentCode = '';
    notifyListeners();
  }
}
