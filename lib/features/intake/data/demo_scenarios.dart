import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Pre-loaded realistic crisis demo preset for instant evaluation.
class DemoScenario {
  const DemoScenario({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.tagEn,
    required this.tagHi,
    required this.promptText,
    required this.imageAssetPath,
    required this.icon,
    this.sampleLatitude,
    this.sampleLongitude,
  });

  final String id;
  final String titleEn;
  final String titleHi;
  final String tagEn;
  final String tagHi;
  final String promptText;
  final String imageAssetPath;
  final IconData icon;
  final double? sampleLatitude;
  final double? sampleLongitude;

  String title(bool isHindi) => isHindi ? titleHi : titleEn;
  String tag(bool isHindi) => isHindi ? tagHi : tagEn;
}

class DemoScenarios {
  const DemoScenarios._();

  static const List<DemoScenario> all = <DemoScenario>[
    DemoScenario(
      id: 'flood_school',
      titleEn: 'Flooded School Street',
      titleHi: 'स्कूल सड़क पर बाढ़',
      tagEn: 'Photo + Hindi/EN',
      tagHi: 'फ़ोटो + हिंदी/EN',
      promptText:
          'प्राइमरी स्कूल गेट के बाहर घुटनों तक पानी भर गया है और बच्चे अंदर फंसे हैं। Please check the electric pole nearby!',
      imageAssetPath: 'assets/demo/demo_flood.jpg',
      icon: LucideIcons.waves,
      sampleLatitude: 25.5941,
      sampleLongitude: 85.1376,
    ),
    DemoScenario(
      id: 'highway_accident',
      titleEn: 'Highway Road Accident',
      titleHi: 'हाईवे सड़क दुर्घटना',
      tagEn: 'Photo + EN',
      tagHi: 'फ़ोटो + EN',
      promptText:
          'Car hit the divider near Milestone 42 on NH-48. Two passengers appear injured and one person is trapped inside. Traffic slowing down.',
      imageAssetPath: 'assets/demo/demo_accident.jpg',
      icon: LucideIcons.car,
      sampleLatitude: 28.4595,
      sampleLongitude: 77.0266,
    ),
    DemoScenario(
      id: 'missing_child',
      titleEn: 'Missing Child Alert',
      titleHi: 'लापता बच्चा अलर्ट',
      tagEn: 'Photo + Hinglish',
      tagHi: 'फ़ोटो + हिंग्लिश',
      promptText:
          'Mera 7 saal ka beta blue school bag aur yellow t-shirt me Platform 1 exit ke paas 30 minute se nahi mil raha hai. Bahut bheed hai.',
      imageAssetPath: 'assets/demo/demo_missing.jpg',
      icon: LucideIcons.userSearch,
      sampleLatitude: 28.6415,
      sampleLongitude: 77.2206,
    ),
  ];
}
