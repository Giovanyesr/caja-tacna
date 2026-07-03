import 'package:flutter/foundation.dart';
import '../model/dashboard_data.dart';
import '../services/supabase_service.dart';

class DashboardViewModel extends ChangeNotifier {
  final SupabaseService _api;

  DashboardData? _dashboard;
  DashboardData? get dashboard => _dashboard;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  DashboardViewModel(this._api);

  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final data = await _api.getDashboard();
      _dashboard = DashboardData.fromJson(data);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }
}
