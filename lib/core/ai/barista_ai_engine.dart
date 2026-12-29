import 'dart:convert';
import 'package:flutter/services.dart';

import '../../data/models/learning_models.dart';
import '../../data/models/quiz_models.dart';
import '../../data/models/recipe_models.dart';
import '../../data/repositories/content_repository.dart';
import '../utils/coffee_math.dart';

class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.topicBadge,
    this.figurePath,
    this.figureCaption,
    this.followUps = const [],
  });

  final String id;
  final bool isUser;
  final String text;
  final DateTime timestamp;
  final String? topicBadge;
  final String? figurePath;
  final String? figureCaption;
  final List<String> followUps;

  Map<String, dynamic> toJson() => {
        'id': id,
        'isUser': isUser,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
        'topicBadge': topicBadge,
        'figurePath': figurePath,
        'figureCaption': figureCaption,
        'followUps': followUps,
      };

  factory AiChatMessage.fromJson(Map<String, dynamic> json) => AiChatMessage(
        id: json['id'] as String? ?? '',
        isUser: json['isUser'] as bool? ?? false,
        text: json['text'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime.now(),
        topicBadge: json['topicBadge'] as String?,
        figurePath: json['figurePath'] as String?,
        figureCaption: json['figureCaption'] as String?,
        followUps:
            (json['followUps'] as List<dynamic>? ?? []).cast<String>(),
      );
}

class _IndexedDoc {
  const _IndexedDoc({
    required this.id,
    required this.topic,
    required this.title,
    required this.searchBlob,
    required this.keywords,
    required this.answer,
    required this.priorityBoost,
    required this.figurePath,
    required this.figureCaption,
    this.followUps = const [],
  });

  final String id;
  final String topic;
  final String title;
  final String searchBlob;
  final Set<String> keywords;
  final String answer;
  final double priorityBoost;
  final String figurePath;
  final String figureCaption;
  final List<String> followUps;
}

/// 100% Offline Barista AI Coach Engine.
/// Provides clean, simple, easy-to-understand answers ALWAYS paired with a
/// relevant visual figure/diagram — completely offline with zero redirection clutter.
class OfflineBaristaAiEngine {
  OfflineBaristaAiEngine(this._contentRepo, {AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  final ContentRepository _contentRepo;
  final AssetBundle _bundle;

  List<_IndexedDoc>? _index;
  Map<String, int> _docFreq = {};

  static const _stopWords = {
    'the', 'a', 'an', 'is', 'are', 'was', 'were', 'be', 'to', 'of', 'and',
    'in', 'on', 'for', 'with', 'at', 'by', 'from', 'as', 'it', 'this', 'that',
    'what', 'how', 'why', 'when', 'where', 'can', 'do', 'does', 'should', 'i',
    'my', 'me', 'you', 'your', 'we', 'our', 'about', 'tell', 'explain', 'give',
    'please', 'make', 'get', 'best', 'good', 'use', 'using', 'into', 'or',
    'show', 'figure', 'image', 'picture', 'diagram',
  };

  static const Map<String, List<String>> _synonyms = {
    'froth': ['steam', 'microfoam', 'milk', 'foam'],
    'frothing': ['steaming', 'microfoam', 'milk'],
    'foam': ['microfoam', 'steam', 'cappuccino'],
    'sour': ['under-extracted', 'acidic', 'fast', 'coarse'],
    'bitter': ['over-extracted', 'burnt', 'ashy', 'slow', 'fine'],
    'watery': ['weak', 'thin', 'under-dosed'],
    'spritz': ['channeling', 'spray', 'bottomless'],
    'spraying': ['channeling', 'puck', 'wdt'],
    'clean': ['cleaning', 'backflush', 'sanitize', 'maintenance'],
    'wash': ['cleaning', 'backflush'],
    'pour-over': ['pourover', 'v60', 'chemex', 'filter'],
    'pourover': ['v60', 'chemex', 'filter'],
    'double': ['doppio'],
    'doppio': ['double', 'espresso'],
    'temp': ['temperature', 'degrees', 'celsius', 'hot'],
    'heat': ['temperature', 'steaming'],
    'grind': ['grinder', 'burr', 'fine', 'coarse', 'dial'],
    'beans': ['arabica', 'robusta', 'roast', 'origin'],
    'curdle': ['soy', 'split', 'plant', 'oat'],
    'ratio': ['dose', 'yield', 'brew', 'water'],
    'chai': ['nepali', 'tea', 'masala'],
    'chiya': ['nepali', 'tea', 'masala'],
    'frappe': ['blended', 'chips', 'mocha'],
    'shake': ['blended', 'oreo', 'ice cream'],
  };

  /// Automatically picks the best visual figure for any coffee topic.
  static (String path, String caption) _figureForText(
    String text, {
    String? preferred,
    String? fallbackCaption,
  }) {
    if (preferred != null && preferred.isNotEmpty) {
      return (preferred, fallbackCaption ?? 'Visual Reference');
    }
    final t = text.toLowerCase();
    if (t.contains('swan')) {
      return ('assets/illustrations/latte_swan.svg', 'Latte Art Figure • Swan');
    }
    if (t.contains('rosetta')) {
      return ('assets/illustrations/latte_rosetta.svg', 'Latte Art Figure • Rosetta');
    }
    if (t.contains('tulip')) {
      return ('assets/illustrations/latte_tulip.svg', 'Latte Art Figure • Tulip');
    }
    if (t.contains('heart')) {
      return ('assets/illustrations/latte_heart.svg', 'Latte Art Figure • Classic Heart');
    }
    if (t.contains('latte art')) {
      return ('assets/images/latte_art_gallery.jpg', 'Latte Art Pattern Reference');
    }
    if (t.contains('v60')) {
      return ('assets/illustrations/brew_v60.svg', 'Hario V60 Pour-Over Figure');
    }
    if (t.contains('chemex')) {
      return ('assets/illustrations/brew_chemex.svg', 'Chemex Pour-Over Figure');
    }
    if (t.contains('aeropress')) {
      return ('assets/illustrations/brew_aeropress.svg', 'AeroPress Brewer Figure');
    }
    if (t.contains('french press')) {
      return ('assets/illustrations/brew_french_press.svg', 'French Press Figure');
    }
    if (t.contains('moka')) {
      return ('assets/illustrations/brew_moka_pot.svg', 'Stovetop Moka Pot Figure');
    }
    if (t.contains('siphon')) {
      return ('assets/illustrations/brew_siphon.svg', 'Vacuum Siphon Figure');
    }
    if (t.contains('turkish')) {
      return ('assets/illustrations/brew_turkish.svg', 'Turkish Cezve Figure');
    }
    if (t.contains('cold brew') || t.contains('iced') || t.contains('frappe') || t.contains('shake')) {
      return ('assets/images/iced_and_blended.jpg', 'Iced & Blended Coffee Reference');
    }
    if (t.contains('milk') || t.contains('steam') || t.contains('microfoam') || t.contains('oat') || t.contains('soy')) {
      return ('assets/images/milk_steaming.jpg', 'Milk Steaming & Microfoam Vortex');
    }
    if (t.contains('wdt') || t.contains('tamp') || t.contains('puck')) {
      return ('assets/illustrations/equip_tamper.svg', 'Puck Preparation & Tamping Figure');
    }
    if (t.contains('grind') || t.contains('burr') || t.contains('coarse') || t.contains('fine')) {
      return ('assets/images/coffee_grinding.jpg', 'Burr Grinder & Grind Size Spectrum');
    }
    if (t.contains('water') || t.contains('tds') || t.contains('alkalinity') || t.contains('mineral')) {
      return ('assets/illustrations/water_science.svg', 'Coffee Water Mineral Balance');
    }
    if (t.contains('roast') || t.contains('arabica') || t.contains('robusta') || t.contains('bean') || t.contains('caffeine') || t.contains('decaf')) {
      return ('assets/images/coffee_beans_roast.jpg', 'Coffee Bean & Roast Spectrum');
    }
    if (t.contains('cupping') || t.contains('taste') || t.contains('flavour') || t.contains('flavor')) {
      return ('assets/images/coffee_tasting_cupping.jpg', 'Coffee Sensory Cupping Table');
    }
    if (t.contains('clean') || t.contains('backflush') || t.contains('cafe') || t.contains('interview') || t.contains('fifo')) {
      return ('assets/images/cafe_operations.jpg', 'Professional Espresso Bar Setup');
    }
    if (t.contains('espresso') || t.contains('ristretto') || t.contains('lungo') || t.contains('crema') || t.contains('channel') || t.contains('solenoid')) {
      return ('assets/images/espresso_extraction.jpg', '9-Bar Espresso Extraction');
    }
    if (t.contains('flat white') || t.contains('cappuccino') || t.contains('latte') || t.contains('cortado') || t.contains('americano') || t.contains('mocha')) {
      return ('assets/images/espresso_classics.jpg', 'Classic Espresso & Milk Drinks');
    }
    return ('assets/images/hero_barista.jpg', 'Barista Academy Reference');
  }

  Future<void> ensureIndexed() async {
    if (_index != null) return;
    final docs = <_IndexedDoc>[];

    // 1. Curated Offline AI Knowledge Base
    try {
      final rawKb = await _bundle.loadString('assets/data/ai_knowledge_base.json');
      final kbList = jsonDecode(rawKb) as List<dynamic>;
      for (final item in kbList) {
        final m = item as Map<String, dynamic>;
        final qs = (m['questions'] as List<dynamic>? ?? []).cast<String>();
        final kws = (m['keywords'] as List<dynamic>? ?? []).cast<String>();
        final title = qs.isNotEmpty ? qs.first : (m['topic'] as String? ?? 'Coffee');
        final blob = '${qs.join(' ')} ${kws.join(' ')} ${m['answer']}';
        final fig = _figureForText(blob);
        docs.add(_IndexedDoc(
          id: m['id'] as String,
          topic: m['topic'] as String? ?? 'Barista Guide',
          title: title,
          searchBlob: blob.toLowerCase(),
          keywords: _tokenize('${qs.join(' ')} ${kws.join(' ')}'),
          answer: m['answer'] as String,
          priorityBoost: 2.2,
          figurePath: fig.$1,
          figureCaption: fig.$2,
          followUps: (m['followUps'] as List<dynamic>? ?? []).cast<String>(),
        ));
      }
    } catch (_) {}

    // 2. All 64 Standardized Recipes
    final recipes = await _contentRepo.getRecipes();
    for (final r in recipes) {
      docs.add(_buildRecipeDoc(r));
    }

    // 3. All 13 Modules, 27 Lessons & Key Terms
    final modules = await _contentRepo.getModules();
    for (final mod in modules) {
      for (final les in mod.lessons) {
        docs.add(_buildLessonDoc(mod, les));
        for (final kt in les.keyTerms) {
          final fig = _figureForText('${kt.term} ${mod.title}', preferred: les.image, fallbackCaption: kt.term);
          docs.add(_IndexedDoc(
            id: 'term_${les.id}_${kt.term}',
            topic: 'Coffee Term',
            title: kt.term,
            searchBlob: '${kt.term} ${kt.definition} ${mod.title}'.toLowerCase(),
            keywords: _tokenize('${kt.term} ${mod.title}'),
            answer: '**${kt.term}**\n\n${kt.definition}',
            priorityBoost: 1.9,
            figurePath: fig.$1,
            figureCaption: fig.$2,
            followUps: ['How to dial in espresso', 'Flat White vs Latte'],
          ));
        }
      }
    }

    // 4. All 10 Troubleshooting Diagnostics
    final troubles = await _contentRepo.getTroubleshootingGuides();
    for (final t in troubles) {
      final fixes = List.generate(
        t.adjustments.length,
        (i) => '${i + 1}. ${t.adjustments[i]}',
      ).join('\n');
      final causes = t.likelyCauses.map((c) => '• $c').join('\n');
      final fig = _figureForText('${t.title} ${t.category}');
      docs.add(_IndexedDoc(
        id: t.id,
        topic: 'Troubleshooting',
        title: t.title,
        searchBlob:
            '${t.title} ${t.category} ${t.severity} ${t.sensoryClues} ${t.likelyCauses.join(' ')}'
                .toLowerCase(),
        keywords: _tokenize('${t.title} ${t.category} ${t.severity}'),
        answer:
            '**${t.title}**\n\n**Why it happens:**\n$causes\n\n**How to fix it:**\n$fixes\n\n**Target:** ${t.targetMetrics}',
        priorityBoost: 2.3,
        figurePath: fig.$1,
        figureCaption: fig.$2,
        followUps: const ['How to dial in espresso', 'Why is my milk too bubbly?', 'How to fix channeling'],
      ));
    }

    // 5. All 12 Equipment Items
    final equipment = await _contentRepo.getEquipment();
    for (final e in equipment) {
      final how = List.generate(
        e.howToUse.length,
        (i) => '${i + 1}. ${e.howToUse[i]}',
      ).join('\n');
      docs.add(_IndexedDoc(
        id: e.id,
        topic: 'Equipment',
        title: e.name,
        searchBlob:
            '${e.name} ${e.category} ${e.purpose} ${e.cleaningMethod} ${e.correctHandling}'
                .toLowerCase(),
        keywords: _tokenize('${e.name} ${e.category} equipment tool'),
        answer:
            '**${e.name}**\n\n${e.purpose}\n\n**How to use:**\n$how\n\n**Cleaning:** ${e.cleaningMethod}',
        priorityBoost: 1.75,
        figurePath: e.svg,
        figureCaption: '${e.name} Diagram',
        followUps: const ['How to clean espresso machine', 'What is WDT?'],
      ));
    }

    // 6. All 8 Latte Art Patterns
    final latteArt = await _contentRepo.getLatteArt();
    for (final p in latteArt) {
      final steps = List.generate(
        p.steps.length,
        (i) => '${i + 1}. ${p.steps[i]}',
      ).join('\n');
      docs.add(_IndexedDoc(
        id: p.id,
        topic: 'Latte Art',
        title: p.name,
        searchBlob:
            '${p.name} latte art pour ${p.difficulty} ${p.milkTexture} ${p.steps.join(' ')}'
                .toLowerCase(),
        keywords: _tokenize('${p.name} latte art pour pattern'),
        answer:
            '**${p.name}** (${p.difficulty})\n\n• **Milk:** ${p.milkTexture}\n• **Cup Angle:** ${p.cupPositioning}\n\n**Steps:**\n$steps\n\n**Practice Tip:** ${p.practiceExercise}',
        priorityBoost: 2.0,
        figurePath: p.svg,
        figureCaption: '${p.name} Pour Figure',
        followUps: const ['How to improve latte art', 'Milk steaming temperatures'],
      ));
    }

    // 7. All 10 Brewing Methods
    final brewers = await _contentRepo.getBrewingMethods();
    for (final b in brewers) {
      final tech = List.generate(
        b.technique.length,
        (i) => '${i + 1}. ${b.technique[i]}',
      ).join('\n');
      docs.add(_IndexedDoc(
        id: b.id,
        topic: 'Brewing Guide',
        title: b.name,
        searchBlob:
            '${b.name} ${b.type} ${b.grindSize} ${b.ratio} ${b.flavorProfile} brew'
                .toLowerCase(),
        keywords: _tokenize('${b.name} ${b.type} brew method'),
        answer:
            '**${b.name}**\n\n• **Grind:** ${b.grindSize}\n• **Water Temp:** ${b.waterTemp}\n• **Ratio:** ${b.ratio}\n• **Time:** ${b.brewTime}\n\n**Steps:**\n$tech',
        priorityBoost: 1.95,
        figurePath: b.svg,
        figureCaption: '${b.name} Diagram',
        followUps: const ['V60 vs Chemex', 'How much water for 20g V60?'],
      ));
    }

    // 8. All 105+ Exam Questions
    final questions = await _contentRepo.getQuestions();
    for (final q in questions) {
      docs.add(_buildQuizDoc(q));
    }

    final df = <String, int>{};
    for (final d in docs) {
      final uniq = _tokenize(d.searchBlob);
      for (final tok in uniq) {
        df[tok] = (df[tok] ?? 0) + 1;
      }
    }

    _index = docs;
    _docFreq = df;
  }

  _IndexedDoc _buildRecipeDoc(CoffeeRecipe r) {
    final ings = r.ingredients.map((i) => '• $i').join('\n');
    final steps = List.generate(
      r.steps.length,
      (i) => '${i + 1}. ${r.steps[i]}',
    ).join('\n');
    return _IndexedDoc(
      id: r.id,
      topic: 'Recipe',
      title: r.name,
      searchBlob:
          '${r.name} recipe make prepare ${r.category} ${r.subtitle} ${r.ingredients.join(' ')}'
              .toLowerCase(),
      keywords: _tokenize('${r.name} recipe make ${r.category}'),
      answer:
          '**${r.name}** (${r.cupSize} • ${r.prepTime})\n\n**Ingredients:**\n$ings\n\n**How to make:**\n$steps\n\n**Serve in:** ${r.servingStandard}',
      priorityBoost: 2.05,
      figurePath: r.image,
      figureCaption: '${r.name} • ${r.category}',
      followUps: const ['Flat White vs Latte', 'Milk steaming temperatures'],
    );
  }

  _IndexedDoc _buildLessonDoc(AcademyModule mod, AcademyLesson les) {
    final bullets = les.revisionPoints.map((p) => '• $p').join('\n');
    final tip = les.proTips.isNotEmpty ? '\n\n**Tip:** ${les.proTips.first}' : '';
    return _IndexedDoc(
      id: les.id,
      topic: mod.title,
      title: les.title,
      searchBlob:
          '${mod.title} ${les.title} ${les.subtitle} ${les.introduction} ${les.beginnerExplanation} ${les.technicalExplanation}'
              .toLowerCase(),
      keywords: _tokenize('${mod.title} ${les.title} ${les.subtitle}'),
      answer:
          '**${les.title}**\n\n${les.beginnerExplanation}\n\n**Key Points:**\n$bullets$tip',
      priorityBoost: 1.5,
      figurePath: les.image,
      figureCaption: les.title,
      followUps: const ['How to dial in espresso', 'Why is my espresso sour?'],
    );
  }

  _IndexedDoc _buildQuizDoc(QuizQuestion q) {
    String correctLine = '';
    if (q.correctIndex != null && q.correctIndex! < q.options.length) {
      correctLine = '**${q.options[q.correctIndex!]}**\n\n';
    } else if (q.correctIndices.isNotEmpty) {
      final picks = q.correctIndices
          .where((i) => i < q.options.length)
          .map((i) => '• ${q.options[i]}')
          .join('\n');
      correctLine = '**Key Points:**\n$picks\n\n';
    } else if (q.correctOrder.isNotEmpty) {
      final ord = List.generate(
        q.correctOrder.length,
        (i) => '${i + 1}. ${q.correctOrder[i]}',
      ).join('\n');
      correctLine = '**Correct Steps:**\n$ord\n\n';
    }
    final fig = _figureForText(
      '${q.prompt} ${q.explanation}',
      preferred: q.image,
      fallbackCaption: 'Barista Concept Figure',
    );
    return _IndexedDoc(
      id: 'quiz_${q.id}',
      topic: 'Barista Answer',
      title: q.prompt,
      searchBlob: '${q.prompt} ${q.options.join(' ')} ${q.explanation}'.toLowerCase(),
      keywords: _tokenize(q.prompt),
      answer: '$correctLine${q.explanation}',
      priorityBoost: 1.4,
      figurePath: fig.$1,
      figureCaption: fig.$2,
      followUps: const ['How to dial in espresso', 'Flat White vs Latte'],
    );
  }

  /// Answers any barista question simply, cleanly, and with a visual figure offline.
  Future<AiChatMessage> answer(String userQuestion) async {
    await ensureIndexed();
    final trimmed = userQuestion.trim();
    final now = DateTime.now();
    final msgId = 'ai_${now.microsecondsSinceEpoch}';

    // 1. Live Natural-Language Coffee Math & Unit Solver
    final mathReply = _trySolveCoffeeMath(trimmed, msgId, now);
    if (mathReply != null) return mathReply;

    // 2. Semantic + Synonym Retrieval across complete local knowledge base
    final rawLower = trimmed.toLowerCase();
    final queryTokens = _tokenize(rawLower);
    final expandedTokens = <String>{...queryTokens};
    for (final t in queryTokens) {
      final syns = _synonyms[t];
      if (syns != null) expandedTokens.addAll(syns);
    }

    final totalDocs = _index!.length;
    final scored = <(_IndexedDoc doc, double score)>[];

    final asksRecipe = rawLower.contains('recipe') ||
        rawLower.contains('how to make') ||
        rawLower.contains('how do i make') ||
        rawLower.contains('ingredients');
    final asksCompare = rawLower.contains(' vs ') ||
        rawLower.contains('versus') ||
        rawLower.contains('difference between');
    final asksTrouble = rawLower.contains('fix') ||
        rawLower.contains('why is my') ||
        rawLower.contains('too sour') ||
        rawLower.contains('too bitter') ||
        rawLower.contains('too bubbly') ||
        rawLower.contains('channeling') ||
        rawLower.contains('watery');

    for (final doc in _index!) {
      var score = 0.0;

      final titleLower = doc.title.toLowerCase();
      if (titleLower.length >= 3 && rawLower.contains(titleLower)) {
        score += 12.0;
      }
      if (rawLower.length >= 4 && doc.searchBlob.contains(rawLower)) {
        score += 9.0;
      }

      for (final tok in expandedTokens) {
        final isDirect = queryTokens.contains(tok);
        final df = _docFreq[tok] ?? 1;
        final idf = 1.0 + (totalDocs / (df + 3)).clamp(0.2, 6.0) * 0.45;

        if (doc.keywords.contains(tok)) {
          score += (isDirect ? 3.2 : 1.3) * idf;
        } else if (doc.searchBlob.contains(tok)) {
          score += (isDirect ? 1.1 : 0.45) * idf;
        }
      }

      if (score <= 0) continue;

      score *= doc.priorityBoost;
      if (asksRecipe && doc.topic == 'Recipe') score *= 1.45;
      if (asksCompare && doc.topic == 'Menu Comparison') score *= 1.65;
      if (asksTrouble && doc.topic == 'Troubleshooting') score *= 1.55;

      scored.add((doc, score));
    }

    scored.sort((a, b) => b.$2.compareTo(a.$2));

    if (scored.isNotEmpty && scored.first.$2 >= 2.2) {
      final best = scored.first.$1;
      return AiChatMessage(
        id: msgId,
        isUser: false,
        text: best.answer,
        timestamp: now,
        topicBadge: best.topic,
        figurePath: best.figurePath,
        figureCaption: best.figureCaption,
        followUps: best.followUps.isNotEmpty
            ? best.followUps
            : const ['How to dial in espresso', 'Flat White vs Latte'],
      );
    }

    // 3. Friendly simple fallback (always includes visual figure, no redirect button)
    return AiChatMessage(
      id: msgId,
      isUser: false,
      text:
          'I could not find an exact match for "$trimmed". Try asking a simple coffee question such as:\n\n• How to make a Flat White or Spanish Iced Latte\n• Why is my espresso too sour or bitter?\n• Flat White vs Café Latte\n• How much water for 24g V60?\n• How to pour a Rosetta or Swan',
      timestamp: now,
      topicBadge: 'Barista Guide',
      figurePath: 'assets/images/hero_barista.jpg',
      figureCaption: 'Barista Academy Reference',
      followUps: const [
        'How to dial in espresso',
        'Flat White vs Latte',
        'Why is my espresso sour?',
        'How much water for 24g V60?',
      ],
    );
  }

  AiChatMessage? _trySolveCoffeeMath(
    String q,
    String msgId,
    DateTime now,
  ) {
    final lower = q.toLowerCase();

    final tempC = RegExp(r'(\d+(?:\.\d+)?)\s*°?\s*c\b').firstMatch(lower);
    if (tempC != null &&
        (lower.contains('f') || lower.contains('fahrenheit') || lower.contains('convert'))) {
      final c = double.parse(tempC.group(1)!);
      final f = CoffeeMath.celsiusToFahrenheit(c);
      return AiChatMessage(
        id: msgId,
        isUser: false,
        text:
            '**${c.toStringAsFixed(1)} °C = ${f.toStringAsFixed(1)} °F**\n\nQuick coffee targets:\n• Kids milk: 45–50 °C (113–122 °F)\n• Regular milk: 55–65 °C (131–149 °F)\n• Espresso water: 88–92 °C (190–198 °F)',
        timestamp: now,
        topicBadge: 'Temperature',
        figurePath: 'assets/illustrations/equip_thermometer.svg',
        figureCaption: 'Milk & Brew Temperature Guide',
        followUps: const ['Milk steaming temperatures', 'Convert 9 bar to psi'],
      );
    }

    final tempF = RegExp(r'(\d+(?:\.\d+)?)\s*°?\s*f\b').firstMatch(lower);
    if (tempF != null &&
        (lower.contains('c') || lower.contains('celsius') || lower.contains('convert'))) {
      final f = double.parse(tempF.group(1)!);
      final c = CoffeeMath.fahrenheitToCelsius(f);
      return AiChatMessage(
        id: msgId,
        isUser: false,
        text: '**${f.toStringAsFixed(1)} °F = ${c.toStringAsFixed(1)} °C**',
        timestamp: now,
        topicBadge: 'Temperature',
        figurePath: 'assets/illustrations/equip_thermometer.svg',
        figureCaption: 'Temperature Conversion',
        followUps: const ['Milk steaming temperatures'],
      );
    }

    final barMatch = RegExp(r'(\d+(?:\.\d+)?)\s*bar\b').firstMatch(lower);
    if (barMatch != null && lower.contains('psi')) {
      final bar = double.parse(barMatch.group(1)!);
      final psi = CoffeeMath.barToPsi(bar);
      return AiChatMessage(
        id: msgId,
        isUser: false,
        text:
            '**${bar.toStringAsFixed(1)} Bar = ${psi.toStringAsFixed(1)} PSI**\n\nStandard espresso brew pressure is 9 Bar (~130.5 PSI), and steam boiler pressure is 1.1–1.5 Bar (~16–22 PSI).',
        timestamp: now,
        topicBadge: 'Machine Pressure',
        figurePath: 'assets/illustrations/equip_espresso_machine.svg',
        figureCaption: 'Espresso Pressure Reference',
      );
    }

    final ozMatch = RegExp(r'(\d+(?:\.\d+)?)\s*(?:fl\s*)?oz\b').firstMatch(lower);
    if (ozMatch != null && (lower.contains('ml') || lower.contains('convert'))) {
      final oz = double.parse(ozMatch.group(1)!);
      final ml = CoffeeMath.ozToMl(oz);
      final g = CoffeeMath.ouncesToGrams(oz);
      return AiChatMessage(
        id: msgId,
        isUser: false,
        text:
            '**${oz.toStringAsFixed(1)} oz Conversion**\n\n• Liquid volume: **${ml.toStringAsFixed(1)} ml**\n• Dry weight: **${g.toStringAsFixed(1)} g**',
        timestamp: now,
        topicBadge: 'Unit Conversion',
        figurePath: 'assets/illustrations/equip_scale.svg',
        figureCaption: 'Barista Measurement Scale',
      );
    }

    final espMatch = RegExp(
      r'(\d+(?:\.\d+)?)\s*g(?:rams?)?\s*(?:in|dose|coffee)?\s*(?:to|->|→|and|for|,)?\s*(\d+(?:\.\d+)?)\s*(?:g|ml)\s*(?:out|yield)?',
    ).firstMatch(lower);
    if (espMatch != null &&
        (lower.contains('ratio') ||
            lower.contains('espresso') ||
            lower.contains('out') ||
            lower.contains('yield'))) {
      final dose = double.parse(espMatch.group(1)!);
      final yieldVal = double.parse(espMatch.group(2)!);
      if (dose >= 6 && dose <= 30 && yieldVal >= 12 && yieldVal <= 120) {
        final res = CoffeeMath.analyzeEspresso(
          doseGrams: dose,
          yieldGrams: yieldVal,
          extractionSeconds: 28,
        );
        return AiChatMessage(
          id: msgId,
          isUser: false,
          text:
              '**Espresso Ratio: 1 : ${res.ratio.toStringAsFixed(2)} (${res.styleLabel})**\n\n• Dose: ${dose.toStringAsFixed(1)} g\n• Yield: ${yieldVal.toStringAsFixed(1)} g / ml\n• Flavor: ${res.tastingNotes}\n• Target time: 25–30 seconds as a starting point.',
          timestamp: now,
          topicBadge: 'Espresso Ratio',
          figurePath: 'assets/images/espresso_extraction.jpg',
          figureCaption: 'Espresso Extraction Figure',
          followUps: const ['Why is my espresso sour?', 'Ristretto vs Lungo'],
        );
      }
    }

    final coffeeGramsMatch =
        RegExp(r'(\d+(?:\.\d+)?)\s*g(?:rams?)?\b').firstMatch(lower);
    if (coffeeGramsMatch != null &&
        (lower.contains('water') ||
            lower.contains('v60') ||
            lower.contains('chemex') ||
            lower.contains('french press') ||
            lower.contains('aeropress') ||
            lower.contains('cold brew') ||
            lower.contains('ratio'))) {
      final g = double.parse(coffeeGramsMatch.group(1)!);
      if (g >= 5 && g <= 500) {
        double ratio = 16.0;
        String method = 'V60 Pour-Over';
        String fig = 'assets/illustrations/brew_v60.svg';
        if (lower.contains('aeropress')) {
          ratio = 14.0;
          method = 'AeroPress';
          fig = 'assets/illustrations/brew_aeropress.svg';
        } else if (lower.contains('french press')) {
          ratio = 14.0;
          method = 'French Press';
          fig = 'assets/illustrations/brew_french_press.svg';
        } else if (lower.contains('chemex')) {
          ratio = 15.0;
          method = 'Chemex';
          fig = 'assets/illustrations/brew_chemex.svg';
        } else if (lower.contains('cold brew')) {
          ratio = 8.0;
          method = 'Cold Brew Concentrate';
          fig = 'assets/illustrations/brew_cold_brew.svg';
        }
        final customRatio =
            RegExp(r'1\s*:\s*(\d+(?:\.\d+)?)').firstMatch(lower);
        if (customRatio != null) {
          ratio = double.parse(customRatio.group(1)!);
        }
        final water = CoffeeMath.waterForCoffee(g, ratio);
        final bloom = g * 3;
        return AiChatMessage(
          id: msgId,
          isUser: false,
          text:
              '**$method Recipe (1:${ratio.toStringAsFixed(ratio == ratio.roundToDouble() ? 0 : 1)})**\n\n• Coffee dose: **${g.toStringAsFixed(1)} g**\n• Total water: **${water.round()} ml**\n• Bloom pour (45 s): **${bloom.round()} ml**\n• Remaining water: **${(water - bloom).clamp(0, 10000).round()} ml**\n\nAdjust grind slightly finer if sour, or coarser if bitter.',
          timestamp: now,
          topicBadge: 'Brew Math',
          figurePath: fig,
          figureCaption: '$method Brewing Figure',
          followUps: const ['V60 step-by-step recipe', 'Grind size for V60'],
        );
      }
    }

    return null;
  }

  Set<String> _tokenize(String input) {
    final cleaned = input
        .toLowerCase()
        .replaceAll(RegExp(r"[^a-z0-9°\s\-]"), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 2 && !_stopWords.contains(w));

    final tokens = <String>{};
    for (final word in cleaned) {
      tokens.add(word);
      if (word.length > 4 && word.endsWith('ing')) {
        tokens.add(word.substring(0, word.length - 3));
      } else if (word.length > 3 && word.endsWith('s') && !word.endsWith('ss')) {
        tokens.add(word.substring(0, word.length - 1));
      }
    }
    return tokens;
  }
}
