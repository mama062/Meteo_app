import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../utils/constants.dart';

class WeatherService {
  // Récupérer la météo pour une ville
  Future<WeatherModel> getWeatherByCity(String cityName, String country) async {
    try {
      final url = Uri.parse(
        '${AppConstants.openWeatherBaseUrl}/weather?q=$cityName,$country&appid=${AppConstants.openWeatherApiKey}&units=metric&lang=fr',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        throw Exception('Erreur API: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Récupérer la météo par coordonnées
  Future<WeatherModel> getWeatherByCoordinates(double lat, double lon) async {
    try {
      final url = Uri.parse(
        '${AppConstants.openWeatherBaseUrl}/weather?lat=$lat&lon=$lon&appid=${AppConstants.openWeatherApiKey}&units=metric&lang=fr',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        throw Exception('Erreur API: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Récupérer la météo pour toutes les villes
  Future<List<WeatherModel>> getAllCitiesWeather() async {
    List<WeatherModel> weatherList = [];

    for (var city in AppConstants.cities) {
      try {
        // Attendre 1 seconde entre chaque appel pour simuler le chargement
        await Future.delayed(const Duration(seconds: 1));

        final weather = await getWeatherByCoordinates(
          city['lat'],
          city['lon'],
        );
        weatherList.add(weather);
      } catch (e) {
        print('Erreur pour ${city['name']}: $e');
        // Continuer même en cas d'erreur
      }
    }

    return weatherList;
  }
}
