import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/features/triage/data/verified_resource_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

void main() {
  late VerifiedResourceRepository repository;

  setUp(() async {
    repository = VerifiedResourceRepository();
    final String jsonText = await File(
      'assets/data/verified_helplines_in.json',
    ).readAsString();
    repository.loadFromJsonString(jsonText);
  });

  group('VerifiedResourceRepository', () {
    test(
      'resolves every ResourceCategory enum key to a verified Indian helpline',
      () {
        for (final ResourceCategory category in ResourceCategory.values) {
          final List<VerifiedResource> resolved = repository
              .resolveResourcesSync(<ResourceCategory>[category]);

          expect(resolved, isNotEmpty);
          expect(
            resolved.any((VerifiedResource r) => r.id == category.key),
            isTrue,
            reason: 'Expected registry entry for ${category.key}',
          );
          expect(
            resolved.any((VerifiedResource r) => r.phoneNumber == '112'),
            isTrue,
            reason: '112 must always be available',
          );
        }
      },
    );

    test(
      'falls back to NATIONAL_EMERGENCY (112) when categories are empty',
      () {
        final List<VerifiedResource> resolved = repository.resolveResourcesSync(
          const <ResourceCategory>[],
        );

        expect(resolved, hasLength(1));
        expect(resolved.first.id, 'NATIONAL_EMERGENCY');
        expect(resolved.first.phoneNumber, '112');
      },
    );
  });
}
