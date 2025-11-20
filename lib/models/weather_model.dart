class WeatherModel {
  final String cityName;
  final String country;
  final double temperature;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;
  final String windDirection;
  final int pressure;
  final int visibility;
  final double feelsLike;
  final double lat;
  final double lon;
  final DateTime sunrise;
  final DateTime sunset;
  final String timezone;

  WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.pressure,
    required this.visibility,
    required this.feelsLike,
    required this.lat,
    required this.lon,
    required this.sunrise,
    required this.sunset,
    required this.timezone,
  });

  // Créer depuis JSON API
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'] ?? '',
      country: json['sys']['country'] ?? '',
      temperature: (json['main']['temp'] as num).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['main'] ?? 'Clear',
      humidity: json['main']['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      windDirection: _getWindDirection(json['wind']['deg'] ?? 0),
      pressure: json['main']['pressure'] ?? 0,
      visibility: json['visibility'] ?? 10000,
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      lat: (json['coord']['lat'] as num).toDouble(),
      lon: (json['coord']['lon'] as num).toDouble(),
      sunrise: DateTime.fromMillisecondsSinceEpoch(
        json['sys']['sunrise'] * 1000,
        isUtc: true,
      ),
      sunset: DateTime.fromMillisecondsSinceEpoch(
        json['sys']['sunset'] * 1000,
        isUtc: true,
      ),
      timezone: json['timezone'].toString(),
    );
  }

  // Convertir la direction du vent en texte
  static String _getWindDirection(int degrees) {
    if (degrees >= 337.5 || degrees < 22.5) return 'Nord';
    if (degrees >= 22.5 && degrees < 67.5) return 'Nord-Est';
    if (degrees >= 67.5 && degrees < 112.5) return 'Est';
    if (degrees >= 112.5 && degrees < 157.5) return 'Sud-Est';
    if (degrees >= 157.5 && degrees < 202.5) return 'Sud';
    if (degrees >= 202.5 && degrees < 247.5) return 'Sud-Ouest';
    if (degrees >= 247.5 && degrees < 292.5) return 'Ouest';
    return 'Nord-Ouest';
  }

  // Formater la température
  String get temperatureFormatted => '${temperature.round()}°C';

  // Formater le vent
  String get windSpeedFormatted => '${windSpeed.round()} km/h';

  // Formater la pression
  String get pressureFormatted => '$pressure hPa';

  // Formater la visibilité
  String get visibilityFormatted => '${(visibility / 1000).round()} km';

  // Formater l'humidité
  String get humidityFormatted => '$humidity%';

  // Description de l'état d'humidité
  String get humidityState {
    if (humidity < 30) return 'Faible';
    if (humidity < 60) return 'Normale';
    if (humidity < 80) return 'Élevée';
    return 'Très élevée';
  }

  // Description de la pression
  String get pressureState {
    if (pressure < 1000) return 'Basse';
    if (pressure < 1020) return 'Normale';
    return 'Haute';
  }

  // Description de la visibilité
  String get visibilityState {
    if (visibility < 1000) return 'Faible';
    if (visibility < 5000) return 'Moyenne';
    return 'Bonne';
  }

  // Formater l'heure de lever du soleil
  String get sunriseFormatted {
    final localTime = sunrise.toLocal();
    return '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
  }

  // Formater l'heure de coucher du soleil
  String get sunsetFormatted {
    final localTime = sunset.toLocal();
    return '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
  }
}
