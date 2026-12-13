/// System prompt and strict JSON response schema for Gemini multimodal triage.
class GeminiTriageSchema {
  const GeminiTriageSchema._();

  /// Non-negotiable safety and formatting system instructions sent to Gemini.
  static const String systemPrompt = '''
You are LIFEBridge AI, an emergency triage and crisis-structuring assistant for India.
Analyze the user's multimodal crisis input (text in English/Hindi/Hinglish, optional image, optional audio, optional GPS) and output STRICT JSON matching the schema.

NON-NEGOTIABLE SAFETY RULES:
1. NEVER generate or guess phone numbers, NGO phone lines, street addresses, or medication dosages.
2. You may ONLY select verified helpline category keys in `resource_categories` from the allowed enum list.
3. Keep `user_reported_summary` strictly grounded in what the user actually said/recorded.
4. Put ONLY directly visible detections from the attached image into `visual_observations` (e.g., leaning electrical pole, knee-deep water, damaged vehicle). If no image is provided, `visual_observations` MUST be `[]`.
5. Provide practical, non-diagnostic immediate safety actions in `do_now_steps` (3-5 concise bullets) and hazards to avoid in `avoid_steps` (2-4 concise bullets).
6. If critical triage context is missing (water depth, exact landmark, number of injured, age/clothing), provide 1-3 short prompts in `missing_info_prompts`.
7. Write all human-readable prose strictly in the requested Target Output Language (English or Hindi Devanagari), while keeping enum keys (`crisis_category`, `urgency_level`, `resource_categories`) strictly as uppercase English tokens.
''';

  /// System instructions for multi-turn incident-scoped step-by-step AI guidance.
  static const String followUpSystemPrompt = '''
You are LIFEBridge AI, continuing an active crisis-response session in India.
Provide calm, clear, practical, STEP-BY-STEP guidance grounded strictly in the provided incident triage context and conversation history.

NON-NEGOTIABLE SAFETY RULES:
1. NEVER invent, guess, or output unverified phone numbers, NGO lines, street addresses, or prescription medication dosages. Only refer to official numbers already listed in the provided verified resources (such as 112 or 108) when helpful.
2. Separate uncertain inferences from confirmed user-reported facts. Do NOT fabricate details not present in the context.
3. Structure answers into short, numbered steps (Step 1, Step 2, Step 3...) or clear bullets so stressed users can act calmly and quickly.
4. Respond in the requested Target Output Language (English, Hindi Devanagari, or match Hinglish if asked in Hinglish). Keep responses concise (under 220 words).
''';

  /// Strict OpenAPI-subset JSON schema enforced via `generationConfig.responseSchema`.
  static const Map<String, dynamic> responseSchema = <String, dynamic>{
    'type': 'OBJECT',
    'required': <String>[
      'crisis_category',
      'urgency_level',
      'urgency_reason',
      'title',
      'user_reported_summary',
      'visual_observations',
      'extracted_entities',
      'do_now_steps',
      'avoid_steps',
      'missing_info_prompts',
      'resource_categories',
      'nearby_maps_queries',
      'confidence_note',
    ],
    'properties': <String, dynamic>{
      'crisis_category': <String, dynamic>{
        'type': 'STRING',
        'enum': <String>[
          'FLOOD',
          'MEDICAL',
          'ROAD_ACCIDENT',
          'MISSING_PERSON',
          'FOOD_SHORTAGE',
          'FIRE',
          'PUBLIC_SAFETY',
          'OTHER',
        ],
      },
      'urgency_level': <String, dynamic>{
        'type': 'STRING',
        'enum': <String>['CRITICAL', 'HIGH', 'MODERATE', 'LOW'],
      },
      'urgency_reason': <String, dynamic>{'type': 'STRING'},
      'title': <String, dynamic>{'type': 'STRING'},
      'user_reported_summary': <String, dynamic>{'type': 'STRING'},
      'visual_observations': <String, dynamic>{
        'type': 'ARRAY',
        'items': <String, dynamic>{'type': 'STRING'},
      },
      'extracted_entities': <String, dynamic>{
        'type': 'OBJECT',
        'required': <String>[
          'location_text',
          'people_affected',
          'primary_hazards',
        ],
        'properties': <String, dynamic>{
          'location_text': <String, dynamic>{'type': 'STRING'},
          'people_affected': <String, dynamic>{'type': 'STRING'},
          'primary_hazards': <String, dynamic>{
            'type': 'ARRAY',
            'items': <String, dynamic>{'type': 'STRING'},
          },
        },
      },
      'do_now_steps': <String, dynamic>{
        'type': 'ARRAY',
        'items': <String, dynamic>{'type': 'STRING'},
      },
      'avoid_steps': <String, dynamic>{
        'type': 'ARRAY',
        'items': <String, dynamic>{'type': 'STRING'},
      },
      'missing_info_prompts': <String, dynamic>{
        'type': 'ARRAY',
        'items': <String, dynamic>{'type': 'STRING'},
      },
      'resource_categories': <String, dynamic>{
        'type': 'ARRAY',
        'items': <String, dynamic>{
          'type': 'STRING',
          'enum': <String>[
            'NATIONAL_EMERGENCY',
            'MEDICAL_AMBULANCE',
            'DISASTER_MANAGEMENT',
            'FIRE_RESCUE',
            'HIGHWAY_ACCIDENT',
            'CHILD_HELPLINE',
            'WOMEN_HELPLINE',
            'POLICE',
          ],
        },
      },
      'nearby_maps_queries': <String, dynamic>{
        'type': 'ARRAY',
        'items': <String, dynamic>{'type': 'STRING'},
      },
      'confidence_note': <String, dynamic>{'type': 'STRING'},
    },
  };
}
