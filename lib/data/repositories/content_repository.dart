import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/flashcard_models.dart';
import '../models/learning_models.dart';
import '../models/quiz_models.dart';
import '../models/recipe_models.dart';

/// Loads and caches all offline JSON learning content bundled in assets/data/.
class ContentRepository {
  ContentRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  List<AcademyModule>? _modules;
  List<CoffeeRecipe>? _recipes;
  List<EquipmentItem>? _equipment;
  List<LatteArtPattern>? _latteArt;
  List<BrewingMethodItem>? _brewingMethods;
  List<QuizCategoryMeta>? _quizCategories;
  List<QuizQuestion>? _questions;
  List<FlashcardDeck>? _flashcardDecks;
  List<FlashcardItem>? _flashcards;
  List<TroubleshootingGuide>? _troubleshooting;
  DailyContentBundle? _dailyContent;

  Future<List<AcademyModule>> getModules() async {
    if (_modules != null) return _modules!;
    final raw = await _bundle.loadString('assets/data/modules.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _modules = list
        .map((e) => AcademyModule.fromJson(e as Map<String, dynamic>))
        .toList();
    return _modules!;
  }

  Future<List<AcademyLesson>> getAllLessons() async {
    final mods = await getModules();
    return [for (final m in mods) ...m.lessons];
  }

  Future<AcademyLesson?> getLessonById(String id) async {
    final lessons = await getAllLessons();
    for (final l in lessons) {
      if (l.id == id) return l;
    }
    return null;
  }

  Future<AcademyModule?> getModuleById(String id) async {
    final mods = await getModules();
    for (final m in mods) {
      if (m.id == id) return m;
    }
    return null;
  }

  Future<List<CoffeeRecipe>> getRecipes() async {
    if (_recipes != null) return _recipes!;
    final raw = await _bundle.loadString('assets/data/recipes.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _recipes = list
        .map((e) => CoffeeRecipe.fromJson(e as Map<String, dynamic>))
        .toList();
    return _recipes!;
  }

  Future<CoffeeRecipe?> getRecipeById(String id) async {
    final list = await getRecipes();
    for (final r in list) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<List<EquipmentItem>> getEquipment() async {
    if (_equipment != null) return _equipment!;
    final raw = await _bundle.loadString('assets/data/equipment.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _equipment = list
        .map((e) => EquipmentItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return _equipment!;
  }

  Future<List<LatteArtPattern>> getLatteArt() async {
    if (_latteArt != null) return _latteArt!;
    final raw = await _bundle.loadString('assets/data/latte_art.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _latteArt = list
        .map((e) => LatteArtPattern.fromJson(e as Map<String, dynamic>))
        .toList();
    return _latteArt!;
  }

  Future<List<BrewingMethodItem>> getBrewingMethods() async {
    if (_brewingMethods != null) return _brewingMethods!;
    final raw = await _bundle.loadString('assets/data/brewing_methods.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _brewingMethods = list
        .map((e) => BrewingMethodItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return _brewingMethods!;
  }

  Future<List<QuizCategoryMeta>> getQuizCategories() async {
    if (_quizCategories != null) return _quizCategories!;
    final raw = await _bundle.loadString('assets/data/quiz_categories.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _quizCategories = list
        .map((e) => QuizCategoryMeta.fromJson(e as Map<String, dynamic>))
        .toList();
    return _quizCategories!;
  }

  Future<List<QuizQuestion>> getQuestions() async {
    if (_questions != null) return _questions!;
    final raw = await _bundle.loadString('assets/data/quizzes.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _questions = list
        .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
        .toList();
    return _questions!;
  }

  Future<List<FlashcardDeck>> getFlashcardDecks() async {
    if (_flashcardDecks != null) return _flashcardDecks!;
    final raw = await _bundle.loadString('assets/data/flashcard_decks.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _flashcardDecks = list
        .map((e) => FlashcardDeck.fromJson(e as Map<String, dynamic>))
        .toList();
    return _flashcardDecks!;
  }

  Future<List<FlashcardItem>> getFlashcards() async {
    if (_flashcards != null) return _flashcards!;
    final raw = await _bundle.loadString('assets/data/flashcards.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _flashcards = list
        .map((e) => FlashcardItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return _flashcards!;
  }

  Future<List<TroubleshootingGuide>> getTroubleshootingGuides() async {
    if (_troubleshooting != null) return _troubleshooting!;
    final raw = await _bundle.loadString('assets/data/troubleshooting.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _troubleshooting = list
        .map((e) => TroubleshootingGuide.fromJson(e as Map<String, dynamic>))
        .toList();
    return _troubleshooting!;
  }

  Future<DailyContentBundle> getDailyContent() async {
    if (_dailyContent != null) return _dailyContent!;
    final raw = await _bundle.loadString('assets/data/daily_content.json');
    _dailyContent =
        DailyContentBundle.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return _dailyContent!;
  }
}
