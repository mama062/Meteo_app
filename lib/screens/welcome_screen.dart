import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'loading_screen.dart';
import '../utils/constants.dart';
import '../main.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: 0, end: 20).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.settings, color: Color(0xFF3498db)),
              SizedBox(width: 10),
              Text('⚙️ Paramètres'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Text('🌙', style: TextStyle(fontSize: 24)),
                  title: const Text('Mode sombre'),
                  subtitle: const Text('Activer le thème sombre'),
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
                  leading: const Text('📍', style: TextStyle(fontSize: 24)),
                  title: const Text('Localisation'),
                  subtitle: const Text('Utiliser ma position actuelle'),
                  trailing: Switch(
                    value: true,
                    onChanged: (value) {},
                    activeColor: const Color(0xFF3498db),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Text('🔔', style: TextStyle(fontSize: 24)),
                  title: const Text('Notifications'),
                  subtitle: const Text('Alertes météo importantes'),
                  trailing: Switch(
                    value: false,
                    onChanged: (value) {},
                    activeColor: const Color(0xFF3498db),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Fermer', style: TextStyle(color: Color(0xFF3498db))),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    _buildNavButton('🏠', true, () {
                      // Déjà sur l'écran d'accueil
                    }),
                    _buildNavButton('📊', false, () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoadingScreen(),
                        ),
                      );
                    }),
                    _buildNavButton('🌍', false, () {
                      // Lancer le chargement pour voir les résultats
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoadingScreen(),
                        ),
                      );
                    }),
                    _buildNavButton('📍', false, () {
                      // Lancer le chargement pour voir les détails
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoadingScreen(),
                        ),
                      );
                    }),
                    _buildThemeButton(context),
                  ],
                ),
              ),
            ),

            // Contenu principal
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Icône météo animée
                    AnimatedBuilder(
                      animation: _floatAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, -_floatAnimation.value),
                          child: const Text(
                            '🌤️',
                            style: TextStyle(fontSize: 100),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 30),

                    // Titre avec gradient
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFF3498db), Color(0xFF2ecc71)],
                      ).createShader(bounds),
                      child: const Text(
                        'Météo Flash',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Sous-titre
                    Text(
                      'Découvrez la météo en temps réel\nde 5 villes du monde',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),

                    const SizedBox(height: 40),

                    // Liste des fonctionnalités
                    _buildFeature(context, '🌡️', 'Température en temps réel'),
                    const SizedBox(height: 12),
                    _buildFeature(context, '💨', 'Vitesse du vent'),
                    const SizedBox(height: 12),
                    _buildFeature(context, '💧', 'Taux d\'humidité'),
                    const SizedBox(height: 12),
                    _buildFeature(context, '🗺️', 'Localisation sur carte'),

                    const SizedBox(height: 50),

                    // Bouton démarrer
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3498db), Color(0xFF2ecc71)],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF3498db).withOpacity(0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoadingScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 20,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Démarrer l\'expérience',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text('→', style: TextStyle(fontSize: 24, color: Colors.white)),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Crédit
                    Text(
                      'Développé avec Flutter 💙',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 20),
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

  Widget _buildNavButton(String emoji, bool isActive, VoidCallback onTap) {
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

  Widget _buildThemeButton(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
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

  Widget _buildFeature(BuildContext context, String emoji, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 15),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
