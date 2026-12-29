import 'package:flutter/material.dart';

class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.requirementText,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String description;
  final String requirementText;
  final IconData icon;
  final Color color;
}

class AchievementsCatalog {
  AchievementsCatalog._();

  static const List<AchievementDefinition> all = [
    AchievementDefinition(
      id: 'ach_coffee_beginner',
      title: 'Coffee Beginner',
      description: 'Took the first step on your journey into specialty coffee.',
      requirementText: 'Complete your first academy lesson',
      icon: Icons.eco_rounded,
      color: Color(0xFF5D7A58),
    ),
    AchievementDefinition(
      id: 'ach_coffee_explorer',
      title: 'Coffee Explorer',
      description: 'Explored coffee origins, beans, roasting, and global coffee culture.',
      requirementText: 'Complete 5 academy lessons',
      icon: Icons.explore_rounded,
      color: Color(0xFFC68B59),
    ),
    AchievementDefinition(
      id: 'ach_espresso_apprentice',
      title: 'Espresso Apprentice',
      description: 'Learned machine anatomy, ratios, and puck preparation fundamentals.',
      requirementText: 'Complete Module 5 (Espresso Fundamentals)',
      icon: Icons.local_cafe_rounded,
      color: Color(0xFF8C5230),
    ),
    AchievementDefinition(
      id: 'ach_espresso_expert',
      title: 'Espresso Expert',
      description: 'Demonstrated command of espresso extraction under examination.',
      requirementText: 'Score 80%+ on an Espresso or Beginner/Intermediate quiz',
      icon: Icons.bolt_rounded,
      color: Color(0xFFD99B52),
    ),
    AchievementDefinition(
      id: 'ach_milk_master',
      title: 'Milk Master',
      description: 'Mastered protein chemistry, temperature control, and microfoam.',
      requirementText: 'Complete Module 7 (Milk Science & Milk Frothing)',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF4D8099),
    ),
    AchievementDefinition(
      id: 'ach_latte_artist',
      title: 'Latte Artist',
      description: 'Studied free pouring physics, cup angles, and signature latte art.',
      requirementText: 'Complete Module 8 (Latte Art Craftsmanship)',
      icon: Icons.favorite_rounded,
      color: Color(0xFFB5483A),
    ),
    AchievementDefinition(
      id: 'ach_brewing_specialist',
      title: 'Brewing Specialist',
      description: 'Mastered pour-over, immersion, recipes, and spaced-repetition drills.',
      requirementText: 'Complete Module 10 or review 15+ flashcards',
      icon: Icons.filter_alt_rounded,
      color: Color(0xFF6F4E37),
    ),
    AchievementDefinition(
      id: 'ach_professional_barista',
      title: 'Professional Barista',
      description: 'Achieved mastery across curriculum, examinations, and bar excellence.',
      requirementText: 'Complete 15+ lessons and pass 3+ quizzes with 80%+',
      icon: Icons.workspace_premium_rounded,
      color: Color(0xFFD89C66),
    ),
  ];
}
