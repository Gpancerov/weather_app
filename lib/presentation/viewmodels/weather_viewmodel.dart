import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/weather_model.dart';
import '../../data/datasources/weather_service.dart';
import '../../data/datasources/city_service.dart'; // Būtinas importas miestų paieškai

class WeatherViewModel extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final CityService _cityService = CityService(); // Sukuriame servisą

  WeatherModel? _weather;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters – kad ekranas matytų būseną
  WeatherModel? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // 🔍 MIESTŲ PAIEŠKOS METODAS (TypeAheadField vidžetui)
  Future<List<String>> loadCities(String pattern) async {
    try {
      // Kreipiamės į servisą gauti miestų sąrašą
      return await _cityService.fetchCities(pattern);
    } catch (e) {
      debugPrint("Klaida ieškant miestų: $e");
      return [];
    }
  }

  // 🌡️ PAGRINDINĖ FUNKCIJA ORAMS KRAUTI
  Future<void> loadWeather(String cityName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // Pranešame ekranui, kad prasidėjo krovimas

    try {
      _weather = await _weatherService.fetchWeather(cityName);
      // Sėkmės atveju išsaugome miestą lokaliai
      await saveLastCity(cityName); 
    } catch (e) {
      _errorMessage = "Nepavyko užkrauti orų";
    } finally {
      _isLoading = false;
      notifyListeners(); // Pranešame ekranui, kad krovimas baigtas
    }
  }

  // 💾 LOKALUS SAUGOJIMAS (Shared Preferences)
  Future<void> saveLastCity(String cityName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_city', cityName);
  }

  Future<String> getLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('last_city') ?? 'Moscow'; // Numatytasis miestas
  }
}
