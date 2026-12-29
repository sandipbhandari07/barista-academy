/// Extensible localization architecture supporting offline multi-language expansion.
class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
  });

  final String code;
  final String name;
  final String nativeName;
}

class AppStrings {
  AppStrings._();

  static const String appName = 'Barista Academy';
  static const String tagline = 'Learn Coffee. Master Skills.';
  static const String appVersion = '1.0.0';

  static const List<AppLanguage> supportedLanguages = [
    AppLanguage(code: 'en', name: 'English', nativeName: 'English'),
    AppLanguage(code: 'es', name: 'Spanish (UI)', nativeName: 'Español'),
    AppLanguage(code: 'fr', name: 'French (UI)', nativeName: 'Français'),
  ];

  static const Map<String, Map<String, String>> _translations = {
    'en': {
      'nav_home': 'Home',
      'nav_learn': 'Learn',
      'nav_practice': 'Practice',
      'nav_tools': 'Tools',
      'nav_progress': 'My Progress',
      'welcome_morning': 'Good Morning, Barista',
      'welcome_afternoon': 'Good Afternoon, Barista',
      'welcome_evening': 'Good Evening, Barista',
      'continue_learning': 'Continue Learning',
      'daily_tip': 'Daily Coffee Tip',
      'daily_challenge': 'Daily Learning Challenge',
      'daily_fact': 'Daily Coffee Fact',
      'quick_tools': 'Quick Barista Tools',
      'recommended': 'Recommended Modules',
      'recent_topics': 'Recently Studied',
      'search_hint': 'Search lessons, recipes, equipment, terms...',
    },
    'es': {
      'nav_home': 'Inicio',
      'nav_learn': 'Aprender',
      'nav_practice': 'Práctica',
      'nav_tools': 'Herramientas',
      'nav_progress': 'Mi Progreso',
      'welcome_morning': 'Buenos Días, Barista',
      'welcome_afternoon': 'Buenas Tardes, Barista',
      'welcome_evening': 'Buenas Noches, Barista',
      'continue_learning': 'Seguir Aprendiendo',
      'daily_tip': 'Consejo Diario de Café',
      'daily_challenge': 'Desafío Diario',
      'daily_fact': 'Dato Cafetero del Día',
      'quick_tools': 'Herramientas Rápidas',
      'recommended': 'Módulos Recomendados',
      'recent_topics': 'Estudiado Recientemente',
      'search_hint': 'Buscar lecciones, recetas, equipos...',
    },
    'fr': {
      'nav_home': 'Accueil',
      'nav_learn': 'Apprendre',
      'nav_practice': 'Pratique',
      'nav_tools': 'Outils',
      'nav_progress': 'Mon Progrès',
      'welcome_morning': 'Bonjour, Barista',
      'welcome_afternoon': 'Bon Après-Midi, Barista',
      'welcome_evening': 'Bonsoir, Barista',
      'continue_learning': 'Continuer à Apprendre',
      'daily_tip': 'Conseil Café du Jour',
      'daily_challenge': 'Défi Quotidien',
      'daily_fact': 'Le Saviez-Vous Café',
      'quick_tools': 'Outils Barista',
      'recommended': 'Modules Recommandés',
      'recent_topics': 'Récemment Étudiés',
      'search_hint': 'Rechercher leçons, recettes, équipements...',
    },
  };

  static String tr(String key, String languageCode) {
    return _translations[languageCode]?[key] ??
        _translations['en']?[key] ??
        key;
  }
}
