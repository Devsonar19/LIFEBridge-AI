import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Visual accent tone assigned to a bundled demo preset card.
enum ScenarioBadgeTone {
  /// Default terracotta/primary crisis preset tone.
  primary,

  /// High-urgency amber/orange tone.
  urgency,

  /// Critical life-safety crimson tone.
  critical,
}

/// Pre-loaded realistic crisis demo preset for instant evaluation.
class DemoScenario {
  /// Creates a bundled crisis scenario preset.
  const DemoScenario({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.subtitleEn,
    required this.subtitleHi,
    required this.promptText,
    required this.imageAssetPath,
    required this.icon,
    required this.tone,
    this.sampleLatitude,
    this.sampleLongitude,
  });

  /// Stable scenario identifier.
  final String id;

  /// English display headline.
  final String titleEn;

  /// Hindi display headline.
  final String titleHi;

  /// English short summary caption.
  final String subtitleEn;

  /// Hindi short summary caption.
  final String subtitleHi;

  /// Pre-filled multilingual emergency prompt text.
  final String promptText;

  /// Asset path of the compressed (`< 80 KB`) JPEG demo photograph.
  final String imageAssetPath;

  /// Unfilled Lucide icon illustrating the emergency category.
  final IconData icon;

  /// Semantic accent tone for the scenario icon badge.
  final ScenarioBadgeTone tone;

  /// Optional sample WGS84 latitude attached to this preset.
  final double? sampleLatitude;

  /// Optional sample WGS84 longitude attached to this preset.
  final double? sampleLongitude;

  /// Localized scenario title.
  String title(bool isHindi) => isHindi ? titleHi : titleEn;

  /// Localized scenario subtitle.
  String subtitle(bool isHindi) => isHindi ? subtitleHi : subtitleEn;
}

/// Static catalog of compressed one-tap demo presets shown on intake.
class DemoScenarios {
  const DemoScenarios._();

  static const List<DemoScenario> all = <DemoScenario>[
    DemoScenario(
      id: 'flood_school',
      titleEn: 'Flooded Street',
      titleHi: 'सड़क पर बाढ़',
      subtitleEn: 'Knee-deep water & sagging power wire',
      subtitleHi: 'घुटनों तक पानी और झुका बिजली का तार',
      promptText:
          'प्राइमरी स्कूल गेट के बाहर घुटनों तक पानी भर गया है और बच्चे अंदर फंसे हैं। Please check the sagging electric pole nearby!',
      imageAssetPath: 'assets/demo/demo_flood.jpg',
      icon: LucideIcons.waves,
      tone: ScenarioBadgeTone.primary,
      sampleLatitude: 25.5941,
      sampleLongitude: 85.1376,
    ),
    DemoScenario(
      id: 'highway_accident',
      titleEn: 'Road Accident',
      titleHi: 'सड़क दुर्घटना',
      subtitleEn: 'Highway collision & injured passengers',
      subtitleHi: 'हाईवे पर टक्कर और घायल यात्री',
      promptText:
          'Car hit the median divider near Milestone 42 on NH-48. Two passengers appear injured and traffic is backing up. Ambulance needed.',
      imageAssetPath: 'assets/demo/demo_accident.jpg',
      icon: LucideIcons.car,
      tone: ScenarioBadgeTone.urgency,
      sampleLatitude: 28.4595,
      sampleLongitude: 77.0266,
    ),
    DemoScenario(
      id: 'missing_child',
      titleEn: 'Missing Person',
      titleHi: 'लापता व्यक्ति',
      subtitleEn: 'Child missing near busy station exit',
      subtitleHi: 'भीड़भाड़ वाले स्टेशन गेट से बच्चा लापता',
      promptText:
          'Mera 7 saal ka beta blue school bag aur yellow t-shirt me Platform 1 exit ke paas 30 minute se nahi mil raha hai. Bahut bheed hai.',
      imageAssetPath: 'assets/demo/demo_missing.jpg',
      icon: LucideIcons.userSearch,
      tone: ScenarioBadgeTone.critical,
      sampleLatitude: 28.6415,
      sampleLongitude: 77.2206,
    ),
  ];
}
