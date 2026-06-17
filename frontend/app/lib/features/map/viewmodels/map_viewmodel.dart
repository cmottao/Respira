import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/place.dart';
import '../services/map_service.dart';

enum MapState { idle, locating, loading, loaded, locationDenied, error }

class MapViewModel extends ChangeNotifier {
  final MapService _service;

  MapState state = MapState.idle;
  String activeFilter = 'todos';
  List<Place> places = [];
  LatLng? userLocation;
  String? selectedPlaceId;
  String? errorMessage;

  MapViewModel(this._service);

  bool get isLoading =>
      state == MapState.loading || state == MapState.locating;
  bool get hasPlaces => places.isNotEmpty;

  Future<void> locateAndLoad() async {
    state = MapState.locating;
    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setDenied('Activa la ubicación en tu dispositivo para continuar.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        // macOS resolves requestPermission() as soon as the dialog appears,
        // not when the user answers it. Re-check after a short pause so the
        // OS has time to register the Allow tap.
        if (permission == LocationPermission.denied) {
          await Future.delayed(const Duration(milliseconds: 600));
          permission = await Geolocator.checkPermission();
        }
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        _setDenied('Permite el acceso a ubicación para ver centros cercanos.');
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        _setDenied(
          'Activa la ubicación en Configuración → Privacidad para continuar.',
        );
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.medium),
      ).timeout(
        const Duration(seconds: 45),
        onTimeout: () => throw TimeoutException('location_timeout'),
      );
      userLocation = LatLng(pos.latitude, pos.longitude);
      await _loadPlaces();
    } on TimeoutException {
      state = MapState.error;
      errorMessage = 'No se pudo obtener la ubicación. Intenta de nuevo.';
      notifyListeners();
    } catch (e) {
      state = MapState.error;
      errorMessage = 'No se pudo obtener la ubicación. Intenta de nuevo.';
      notifyListeners();
    }
  }

  Future<void> setFilter(String keyword) async {
    if (activeFilter == keyword && state == MapState.loaded) return;
    activeFilter = keyword;
    notifyListeners();
    await _loadPlaces();
  }

  void selectPlace(String? id) {
    if (selectedPlaceId == id) return;
    selectedPlaceId = id;
    notifyListeners();
  }

  Future<void> retry() => locateAndLoad();

  Future<void> _loadPlaces() async {
    if (userLocation == null) return;
    state = MapState.loading;
    notifyListeners();

    try {
      places = await _service.fetchNearby(
        lat: userLocation!.latitude,
        lon: userLocation!.longitude,
        keyword: activeFilter,
      );
      state = MapState.loaded;
    } on MapException catch (e) {
      state = MapState.error;
      errorMessage = e.message;
    } catch (_) {
      state = MapState.error;
      errorMessage = 'No se pudieron cargar los centros. Intenta de nuevo.';
    }
    notifyListeners();
  }

  void _setDenied(String message) {
    state = MapState.locationDenied;
    errorMessage = message;
    notifyListeners();
  }
}
