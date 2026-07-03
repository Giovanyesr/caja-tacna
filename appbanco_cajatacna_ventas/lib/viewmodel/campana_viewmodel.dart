import 'package:flutter/foundation.dart';
import '../model/campana.dart';
import '../services/supabase_service.dart';

class CampanaViewModel extends ChangeNotifier {
  final SupabaseService _api;

  CampanaViewModel(this._api);

  List<Campana> _campanas = [];
  List<Campana> get campanas => _campanas;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadCampanas() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final data = await _api.getCampanas();
      _campanas = data.map((j) => Campana.fromJson(j)).toList();
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> gestionar(String campanaId) async {
    try {
      await _api.gestionarCampana(campanaId);
      await loadCampanas();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
