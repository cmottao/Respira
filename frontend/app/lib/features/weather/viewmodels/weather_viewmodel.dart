import 'package:flutter/foundation.dart';

import 'package:app/features/auth/services/backend_auth_service.dart';
import '../models/weather_data.dart';
import '../services/weather_service.dart';

enum WeatherState { idle, loading, loaded, error }

class WeatherViewModel extends ChangeNotifier {
  final WeatherService _service;

  WeatherState state = WeatherState.idle;
  WeatherData? data;
  String? errorMessage;

  WeatherViewModel(this._service);

  bool get isLoading => state == WeatherState.loading && data == null;
  bool get hasError => state == WeatherState.error;
  bool get hasData => state == WeatherState.loaded;

  Future<void> load() async {
    state = WeatherState.loading;
    notifyListeners();
    try {
      data = await _service.fetchWeather();
      state = WeatherState.loaded;
    } on WeatherException catch (e) {
      errorMessage = e.message;
      state = WeatherState.error;
    } on BackendAuthException catch (e) {
      errorMessage = e.message;
      state = WeatherState.error;
    } catch (_) {
      errorMessage = 'No se pudo obtener el clima. Intenta de nuevo';
      state = WeatherState.error;
    }
    notifyListeners();
  }
}
