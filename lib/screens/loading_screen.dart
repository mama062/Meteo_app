import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../service/weather_service.dart';
import '../models/weather_model.dart';
import '../utils/constants.dart';
import '../main.dart';
import 'results_screen.dart';
import 'welcome_screen.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({Key? key}) : super(key: key);

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  double _progress = 0.0;
  int _currentMessageIndex = 0;
  int _completedCities = 0;
  List<WeatherModel> _weatherData = [];
  final WeatherService _weatherService = WeatherService();
  Timer? _messageTimer;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _startLoading();
    _startMessageRotation();
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    super.dispose();
  }

  void _startMessageRotation() {
    _messageTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          _currentMessageIndex =
              (_currentMessageIndex + 1) % AppConstants.loadingMessages.length;
        });
      }
    });
  }

  Future<void> _startLoading() async {
    try {
      for (int i = 0; i < AppConstants.cities.length; i++) {
        final city = AppConstants.cities[i];

        // Récupérer les données météo
        final weather = await _weatherService.getWeatherByCoordinates(
          city['lat'],
          city['lon'],
        );

        if (mounted) {
          setState(() {
            _weatherData.add(weather);
            _completedCities = i + 1;
            _progress = (_completedCities / AppConstants.cities.length);
          });
        }

        // Attendre un peu entre chaque requête
        if (i < AppConstants.cities.length - 1) {
          await Future.delayed(const Duration(milliseconds: 800));
        }
      }

      // Chargement terminé - rester sur la page
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
        });
        _showErrorDialog();
      }
    }
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('❌ Erreur de connexion'),
        content: const Text(
          'Impossible de récupérer les données météo.\nVérifiez votre connexion internet.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _progress = 0.0;
                _completedCities = 0;
                _weatherData = [];
                _hasError = false;
              });
              _startLoading();
            },
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.settings, color: Color(0xFF3498db)),
              SizedBox(width: 10),
              Text('Paramètres'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.palette),
                title: const Text('Thème'),
                trailing: Consumer<ThemeProvider>(
                  builder: (context, themeProvider, child) {
                    return Switch(
                      value: themeProvider.isDarkMode,
                      onChanged: (value) {
                        themeProvider.toggleTheme();
                      },
                      activeColor: const Color(0xFF3498db),
                    );
                  },
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text('Actualisation auto'),
                trailing: Switch(
                  value: false,
                  onChanged: (value) {},
                  activeColor: const Color(0xFF3498db),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Barre de statut mobile
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    TimeOfDay.now().format(context),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Row(
                    children: const [
                      Text('📶 ', style: TextStyle(fontSize: 16)),
                      Text('🔋', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ],
              ),
            ),

            // Navigation mobile intégrée
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavButton(context, '🏠', false, () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                            (route) => false,
                      );
                    }),
                    _buildNavButton(context, '📊', true, () {
                      // Déjà sur la page de chargement
                    }),
                    _buildNavButton(context, '🌍', false, () {
                      // Naviguer vers résultats si les données sont chargées
                      if (_weatherData.isNotEmpty && _progress >= 1.0) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ResultsScreen(weatherData: _weatherData),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Veuillez attendre la fin du chargement')),
                        );
                      }
                    }),
                    _buildNavButton(context, '📍', false, () {
                      // Naviguer vers résultats si les données sont chargées
                      if (_weatherData.isNotEmpty && _progress >= 1.0) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ResultsScreen(weatherData: _weatherData),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Veuillez attendre la fin du chargement')),
                        );
                      }
                    }),
                    _buildThemeButton(context, themeProvider),
                  ],
                ),
              ),
            ),

            // Contenu principal
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Titre
                    Text(
                      'Récupération des données...',
                      style: Theme.of(context).textTheme.displayMedium,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 50),

                    // Barre de progression
                    Stack(
                      children: [
                        Container(
                          height: 30,
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey[800]
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          height: 30,
                          width: MediaQuery.of(context).size.width * 0.9 * _progress,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF3498db), Color(0xFF2ecc71)],
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // Pourcentage
                    Text(
                      '${(_progress * 100).toInt()}%',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: const Color(0xFF3498db),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Message dynamique
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        AppConstants.loadingMessages[_currentMessageIndex],
                        key: ValueKey(_currentMessageIndex),
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 50),

                    // Liste des villes
                    ...AppConstants.cities.asMap().entries.map((entry) {
                      final index = entry.key;
                      final city = entry.value;
                      final isCompleted = _completedCities > index;
                      final isLoading = _completedCities == index;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _buildCityItem(
                          city['flag'],
                          '${city['name']}, ${city['country']}',
                          isCompleted,
                          isLoading,
                        ),
                      );
                    }).toList(),

                    const SizedBox(height: 30),

                    // Bouton pour voir les résultats (visible seulement quand chargement terminé)
                    if (_progress >= 1.0 && _weatherData.length == AppConstants.cities.length)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ResultsScreen(weatherData: _weatherData),
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_circle),
                          label: const Text('Voir les résultats'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            backgroundColor: const Color(0xFF2ecc71),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSettingsDialog(context),
        backgroundColor: const Color(0xFF3498db),
        child: const Icon(Icons.settings, color: Colors.white),
      ),
    );
  }

  Widget _buildNavButton(BuildContext context, String emoji, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isActive
              ? const LinearGradient(
            colors: [Color(0xFF3498db), Color(0xFF2ecc71)],
          )
              : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          emoji,
          style: TextStyle(
            fontSize: 24,
            color: isActive ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
      ),
    );
  }

  Widget _buildThemeButton(BuildContext context, ThemeProvider themeProvider) {
    return GestureDetector(
      onTap: () => themeProvider.toggleTheme(),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF3498db), width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          themeProvider.isDarkMode ? '☀️' : '🌙',
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }

  Widget _buildCityItem(
      String flag,
      String cityName,
      bool isCompleted,
      bool isLoading,
      ) {
    String statusIcon;
    if (isCompleted) {
      statusIcon = '✅';
    } else if (isLoading) {
      statusIcon = '⏳';
    } else {
      statusIcon = '⏱️';
    }

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isLoading
            ? [
          BoxShadow(
            color: const Color(0xFF3498db).withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          )
        ]
            : null,
      ),
      child: Row(
        children: [
          Text(statusIcon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 15),
          Text(
            '$flag $cityName',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: isLoading ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
