import 'package:equatable/equatable.dart';

/// Allowed emergency resource enum keys that Gemini may return.
enum ResourceCategory {
  nationalEmergency('NATIONAL_EMERGENCY'),
  medicalAmbulance('MEDICAL_AMBULANCE'),
  disasterManagement('DISASTER_MANAGEMENT'),
  fireRescue('FIRE_RESCUE'),
  highwayAccident('HIGHWAY_ACCIDENT'),
  childHelpline('CHILD_HELPLINE'),
  womenHelpline('WOMEN_HELPLINE'),
  police('POLICE');

  const ResourceCategory(this.key);

  final String key;

  static ResourceCategory? tryParse(String raw) {
    final String normalized = raw.trim().toUpperCase();
    for (final ResourceCategory value in ResourceCategory.values) {
      if (value.key == normalized) {
        return value;
      }
    }
    return null;
  }
}

/// Static, audited official emergency helpline entry.
class VerifiedResource extends Equatable {
  const VerifiedResource({
    required this.id,
    required this.serviceNameEn,
    required this.serviceNameHi,
    required this.phoneNumber,
    this.secondaryNumber,
    required this.categoryEn,
    required this.categoryHi,
    required this.descriptionEn,
    required this.descriptionHi,
    this.isPrimarySos = false,
  });

  final String id;
  final String serviceNameEn;
  final String serviceNameHi;
  final String phoneNumber;
  final String? secondaryNumber;
  final String categoryEn;
  final String categoryHi;
  final String descriptionEn;
  final String descriptionHi;
  final bool isPrimarySos;

  String serviceName(String localeCode) =>
      localeCode == 'hi' ? serviceNameHi : serviceNameEn;

  String categoryLabel(String localeCode) =>
      localeCode == 'hi' ? categoryHi : categoryEn;

  String description(String localeCode) =>
      localeCode == 'hi' ? descriptionHi : descriptionEn;

  factory VerifiedResource.fromJson(Map<String, dynamic> json) {
    return VerifiedResource(
      id: (json['id'] as String?) ?? 'NATIONAL_EMERGENCY',
      serviceNameEn: (json['service_name_en'] as String?) ?? '',
      serviceNameHi: (json['service_name_hi'] as String?) ?? '',
      phoneNumber: (json['phone_number'] as String?) ?? '112',
      secondaryNumber: json['secondary_number'] as String?,
      categoryEn: (json['category_en'] as String?) ?? '',
      categoryHi: (json['category_hi'] as String?) ?? '',
      descriptionEn: (json['description_en'] as String?) ?? '',
      descriptionHi: (json['description_hi'] as String?) ?? '',
      isPrimarySos: (json['is_primary_sos'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'service_name_en': serviceNameEn,
        'service_name_hi': serviceNameHi,
        'phone_number': phoneNumber,
        if (secondaryNumber != null) 'secondary_number': secondaryNumber,
        'category_en': categoryEn,
        'category_hi': categoryHi,
        'description_en': descriptionEn,
        'description_hi': descriptionHi,
        'is_primary_sos': isPrimarySos,
      };

  @override
  List<Object?> get props => <Object?>[
        id,
        serviceNameEn,
        serviceNameHi,
        phoneNumber,
        secondaryNumber,
        categoryEn,
        categoryHi,
        descriptionEn,
        descriptionHi,
        isPrimarySos,
      ];
}
