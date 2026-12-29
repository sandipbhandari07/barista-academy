import 'dart:io';

import 'package:barista_academy/core/ai/barista_ai_engine.dart';
import 'package:barista_academy/data/repositories/content_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestDiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}

void main() {
  late OfflineBaristaAiEngine ai;

  setUpAll(() async {
    final bundle = _TestDiskBundle();
    final repo = ContentRepository(bundle: bundle);
    ai = OfflineBaristaAiEngine(repo, bundle: bundle);
    await ai.ensureIndexed();
  });

  group('100% Offline Barista AI Engine Tests', () {
    test('Answers standardized café recipes cleanly with a visual figure', () async {
      final res = await ai.answer('How do I make a Java Chips Frappe?');
      expect(res.text.toLowerCase(), contains('java chips frappe'));
      expect(res.text.toLowerCase(), contains('chocolate chips'));
      expect(res.figurePath, isNotNull);
      expect(File(res.figurePath!).existsSync(), isTrue);
    });

    test('Answers side-by-side beverage & bean comparisons with visual figures', () async {
      final res = await ai.answer('Flat White vs Latte');
      expect(res.text.toLowerCase(), contains('double espresso'));
      expect(res.text.toLowerCase(), contains('15%'));
      expect(res.figurePath, isNotNull);
      expect(File(res.figurePath!).existsSync(), isTrue);

      final beanRes = await ai.answer('Difference between Arabica and Robusta');
      expect(beanRes.text.toLowerCase(), contains('arabica'));
      expect(beanRes.text.toLowerCase(), contains('robusta'));
      expect(beanRes.figurePath, isNotNull);
      expect(File(beanRes.figurePath!).existsSync(), isTrue);
    });

    test('Diagnoses espresso & milk troubleshooting with visual figures', () async {
      final sour = await ai.answer('Why is my espresso too sour?');
      expect(sour.text.toLowerCase(), contains('finer'));
      expect(sour.figurePath, isNotNull);
      expect(File(sour.figurePath!).existsSync(), isTrue);

      final milk = await ai.answer('Why is my milk too bubbly?');
      expect(milk.text.toLowerCase(), contains('vortex'));
      expect(milk.figurePath, isNotNull);
      expect(File(milk.figurePath!).existsSync(), isTrue);
    });

    test('Solves live coffee ratio & unit conversion math offline with figures', () async {
      final v60 = await ai.answer('How much water for 24g V60?');
      expect(v60.text, contains('384 ml'));
      expect(v60.text, contains('72 ml'));
      expect(v60.figurePath, isNotNull);
      expect(File(v60.figurePath!).existsSync(), isTrue);

      final esp = await ai.answer('18g in 45g out espresso ratio');
      expect(esp.text, contains('1 : 2.50'));
      expect(esp.figurePath, isNotNull);

      final temp = await ai.answer('Convert 65C to F');
      expect(temp.text, contains('149.0 °F'));
      expect(temp.figurePath, isNotNull);

      final psi = await ai.answer('Convert 9 bar to psi');
      expect(psi.text, contains('130.5 PSI'));
      expect(psi.figurePath, isNotNull);
    });

    test('Answers technical espresso equipment & latte art questions with figures', () async {
      final valve = await ai.answer('What does a 3-way solenoid valve do?');
      expect(valve.text.toLowerCase(), contains('pressure'));
      expect(valve.figurePath, isNotNull);
      expect(File(valve.figurePath!).existsSync(), isTrue);

      final swan = await ai.answer('How do I pour a Graceful Swan latte art?');
      expect(swan.text.toLowerCase(), contains('swan'));
      expect(swan.figurePath, isNotNull);
      expect(File(swan.figurePath!).existsSync(), isTrue);
    });

    test('Handles out-of-domain queries gracefully offline with fallback visual figure', () async {
      final res = await ai.answer('zxqvbnm12345');
      expect(res.text, isNotEmpty);
      expect(res.followUps, isNotEmpty);
      expect(res.figurePath, isNotNull);
      expect(File(res.figurePath!).existsSync(), isTrue);
    });
  });
}
