class KeyTerm {
  const KeyTerm({required this.term, required this.definition});

  final String term;
  final String definition;

  factory KeyTerm.fromJson(Map<String, dynamic> json) => KeyTerm(
        term: json['term'] as String? ?? '',
        definition: json['definition'] as String? ?? '',
      );
}

class LessonCheckpoint {
  const LessonCheckpoint({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  factory LessonCheckpoint.fromJson(Map<String, dynamic> json) =>
      LessonCheckpoint(
        question: json['question'] as String? ?? '',
        options: (json['options'] as List<dynamic>? ?? []).cast<String>(),
        correctIndex: json['correctIndex'] as int? ?? 0,
        explanation: json['explanation'] as String? ?? '',
      );
}

class AcademyLesson {
  const AcademyLesson({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.readMinutes,
    required this.subtitle,
    required this.image,
    this.interactiveWidget,
    required this.introduction,
    required this.beginnerExplanation,
    required this.technicalExplanation,
    required this.keyTerms,
    required this.steps,
    required this.practicalExample,
    required this.proTips,
    required this.commonMistakes,
    required this.revisionPoints,
    required this.checkpoint,
  });

  final String id;
  final String moduleId;
  final String title;
  final int readMinutes;
  final String subtitle;
  final String image;
  final String? interactiveWidget;
  final String introduction;
  final String beginnerExplanation;
  final String technicalExplanation;
  final List<KeyTerm> keyTerms;
  final List<String> steps;
  final String practicalExample;
  final List<String> proTips;
  final List<String> commonMistakes;
  final List<String> revisionPoints;
  final LessonCheckpoint checkpoint;

  factory AcademyLesson.fromJson(Map<String, dynamic> json) => AcademyLesson(
        id: json['id'] as String,
        moduleId: json['moduleId'] as String,
        title: json['title'] as String,
        readMinutes: json['readMinutes'] as int? ?? 5,
        subtitle: json['subtitle'] as String? ?? '',
        image: json['image'] as String? ?? 'assets/images/hero_barista.jpg',
        interactiveWidget: json['interactiveWidget'] as String?,
        introduction: json['introduction'] as String? ?? '',
        beginnerExplanation: json['beginnerExplanation'] as String? ?? '',
        technicalExplanation: json['technicalExplanation'] as String? ?? '',
        keyTerms: (json['keyTerms'] as List<dynamic>? ?? [])
            .map((e) => KeyTerm.fromJson(e as Map<String, dynamic>))
            .toList(),
        steps: (json['steps'] as List<dynamic>? ?? []).cast<String>(),
        practicalExample: json['practicalExample'] as String? ?? '',
        proTips: (json['proTips'] as List<dynamic>? ?? []).cast<String>(),
        commonMistakes:
            (json['commonMistakes'] as List<dynamic>? ?? []).cast<String>(),
        revisionPoints:
            (json['revisionPoints'] as List<dynamic>? ?? []).cast<String>(),
        checkpoint: LessonCheckpoint.fromJson(
          json['checkpoint'] as Map<String, dynamic>? ?? {},
        ),
      );
}

class AcademyModule {
  const AcademyModule({
    required this.id,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.level,
    required this.estimatedMinutes,
    required this.heroImage,
    required this.svg,
    required this.relatedQuizCategory,
    this.interactiveType,
    required this.lessons,
  });

  final String id;
  final int number;
  final String title;
  final String subtitle;
  final String level;
  final int estimatedMinutes;
  final String heroImage;
  final String svg;
  final String relatedQuizCategory;
  final String? interactiveType;
  final List<AcademyLesson> lessons;

  factory AcademyModule.fromJson(Map<String, dynamic> json) => AcademyModule(
        id: json['id'] as String,
        number: json['number'] as int,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String? ?? '',
        level: json['level'] as String? ?? 'Beginner',
        estimatedMinutes: json['estimatedMinutes'] as int? ?? 20,
        heroImage:
            json['heroImage'] as String? ?? 'assets/images/hero_barista.jpg',
        svg: json['svg'] as String? ?? 'assets/illustrations/coffee_origin.svg',
        relatedQuizCategory:
            json['relatedQuizCategory'] as String? ?? 'coffee_knowledge',
        interactiveType: json['interactiveType'] as String?,
        lessons: (json['lessons'] as List<dynamic>? ?? [])
            .map((e) => AcademyLesson.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class EquipmentItem {
  const EquipmentItem({
    required this.id,
    required this.name,
    required this.category,
    required this.svg,
    required this.photo,
    required this.purpose,
    required this.howToUse,
    required this.correctHandling,
    required this.cleaningMethod,
    required this.commonMistakes,
  });

  final String id;
  final String name;
  final String category;
  final String svg;
  final String photo;
  final String purpose;
  final List<String> howToUse;
  final String correctHandling;
  final String cleaningMethod;
  final List<String> commonMistakes;

  factory EquipmentItem.fromJson(Map<String, dynamic> json) => EquipmentItem(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String? ?? 'Barista Tool',
        svg: json['svg'] as String? ?? 'assets/illustrations/equip_tamper.svg',
        photo: json['photo'] as String? ??
            'assets/images/espresso_equipment.jpg',
        purpose: json['purpose'] as String? ?? '',
        howToUse: (json['howToUse'] as List<dynamic>? ?? []).cast<String>(),
        correctHandling: json['correctHandling'] as String? ?? '',
        cleaningMethod: json['cleaningMethod'] as String? ?? '',
        commonMistakes:
            (json['commonMistakes'] as List<dynamic>? ?? []).cast<String>(),
      );
}

class LatteArtPattern {
  const LatteArtPattern({
    required this.id,
    required this.name,
    required this.difficulty,
    required this.svg,
    required this.photo,
    required this.milkTexture,
    required this.cupPositioning,
    required this.pouringAngle,
    required this.pouringSpeed,
    required this.steps,
    required this.commonMistakes,
    required this.practiceExercise,
  });

  final String id;
  final String name;
  final String difficulty;
  final String svg;
  final String photo;
  final String milkTexture;
  final String cupPositioning;
  final String pouringAngle;
  final String pouringSpeed;
  final List<String> steps;
  final List<String> commonMistakes;
  final String practiceExercise;

  factory LatteArtPattern.fromJson(Map<String, dynamic> json) =>
      LatteArtPattern(
        id: json['id'] as String,
        name: json['name'] as String,
        difficulty: json['difficulty'] as String? ?? 'Beginner',
        svg: json['svg'] as String? ?? 'assets/illustrations/latte_heart.svg',
        photo: json['photo'] as String? ??
            'assets/images/latte_art_gallery.jpg',
        milkTexture: json['milkTexture'] as String? ?? '',
        cupPositioning: json['cupPositioning'] as String? ?? '',
        pouringAngle: json['pouringAngle'] as String? ?? '',
        pouringSpeed: json['pouringSpeed'] as String? ?? '',
        steps: (json['steps'] as List<dynamic>? ?? []).cast<String>(),
        commonMistakes:
            (json['commonMistakes'] as List<dynamic>? ?? []).cast<String>(),
        practiceExercise: json['practiceExercise'] as String? ?? '',
      );
}

class BrewTroublePair {
  const BrewTroublePair({required this.issue, required this.fix});
  final String issue;
  final String fix;

  factory BrewTroublePair.fromJson(Map<String, dynamic> json) =>
      BrewTroublePair(
        issue: json['issue'] as String? ?? '',
        fix: json['fix'] as String? ?? '',
      );
}

class BrewingMethodItem {
  const BrewingMethodItem({
    required this.id,
    required this.name,
    required this.type,
    required this.svg,
    required this.photo,
    required this.equipment,
    required this.grindSize,
    required this.waterTemp,
    required this.ratio,
    required this.brewTime,
    required this.bloomSeconds,
    required this.totalSeconds,
    required this.flavorProfile,
    required this.technique,
    required this.troubleshooting,
  });

  final String id;
  final String name;
  final String type;
  final String svg;
  final String photo;
  final List<String> equipment;
  final String grindSize;
  final String waterTemp;
  final String ratio;
  final String brewTime;
  final int bloomSeconds;
  final int totalSeconds;
  final String flavorProfile;
  final List<String> technique;
  final List<BrewTroublePair> troubleshooting;

  factory BrewingMethodItem.fromJson(Map<String, dynamic> json) =>
      BrewingMethodItem(
        id: json['id'] as String,
        name: json['name'] as String,
        type: json['type'] as String? ?? 'Manual',
        svg: json['svg'] as String? ?? 'assets/illustrations/brew_v60.svg',
        photo:
            json['photo'] as String? ?? 'assets/images/brewing_methods.jpg',
        equipment: (json['equipment'] as List<dynamic>? ?? []).cast<String>(),
        grindSize: json['grindSize'] as String? ?? '',
        waterTemp: json['waterTemp'] as String? ?? '',
        ratio: json['ratio'] as String? ?? '',
        brewTime: json['brewTime'] as String? ?? '',
        bloomSeconds: json['bloomSeconds'] as int? ?? 45,
        totalSeconds: json['totalSeconds'] as int? ?? 180,
        flavorProfile: json['flavorProfile'] as String? ?? '',
        technique: (json['technique'] as List<dynamic>? ?? []).cast<String>(),
        troubleshooting: (json['troubleshooting'] as List<dynamic>? ?? [])
            .map((e) => BrewTroublePair.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class TroubleshootingGuide {
  const TroubleshootingGuide({
    required this.id,
    required this.title,
    required this.category,
    required this.severity,
    required this.icon,
    required this.sensoryClues,
    required this.likelyCauses,
    required this.adjustments,
    required this.targetMetrics,
  });

  final String id;
  final String title;
  final String category;
  final String severity;
  final String icon;
  final String sensoryClues;
  final List<String> likelyCauses;
  final List<String> adjustments;
  final String targetMetrics;

  factory TroubleshootingGuide.fromJson(Map<String, dynamic> json) =>
      TroubleshootingGuide(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String? ?? 'Espresso',
        severity: json['severity'] as String? ?? 'Diagnostic',
        icon: json['icon'] as String? ?? 'build',
        sensoryClues: json['sensoryClues'] as String? ?? '',
        likelyCauses:
            (json['likelyCauses'] as List<dynamic>? ?? []).cast<String>(),
        adjustments:
            (json['adjustments'] as List<dynamic>? ?? []).cast<String>(),
        targetMetrics: json['targetMetrics'] as String? ?? '',
      );
}

class DailyTip {
  const DailyTip({
    required this.title,
    required this.body,
    required this.moduleId,
  });

  final String title;
  final String body;
  final String moduleId;

  factory DailyTip.fromJson(Map<String, dynamic> json) => DailyTip(
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        moduleId: json['moduleId'] as String? ?? 'mod_01',
      );
}

class DailyContentBundle {
  const DailyContentBundle({required this.tips, required this.facts});

  final List<DailyTip> tips;
  final List<String> facts;

  factory DailyContentBundle.fromJson(Map<String, dynamic> json) =>
      DailyContentBundle(
        tips: (json['tips'] as List<dynamic>? ?? [])
            .map((e) => DailyTip.fromJson(e as Map<String, dynamic>))
            .toList(),
        facts: (json['facts'] as List<dynamic>? ?? []).cast<String>(),
      );
}
