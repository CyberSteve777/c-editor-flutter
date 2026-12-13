import 'dart:convert';

import 'package:c_editor/data/repository/zombie_repository.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Future.wait([
      ResourceNames.ensureLoaded(),
      ZombieRepository().init(),
    ]);
  });

  test('davezombie resolves its resource name and supplied icon', () async {
    final repo = ZombieRepository();
    final dave = repo.getZombieById('davezombie');
    expect(dave, isNotNull);
    expect(dave!.name, 'zombie_davezombie');
    expect(dave.tags, contains(ZombieTag.chinese));
    expect(dave.iconAssetPath, 'assets/images/zombies/zombie_davezombie.webp');
    final bytes = await rootBundle.load(dave.iconAssetPath!);
    expect(bytes.lengthInBytes, greaterThan(0));
    expect(
      repo.allZombies.where((zombie) => zombie.id == 'davezombie'),
      hasLength(1),
    );
    expect(repo.allZombies.last.id, 'stay_tuned');
  });

  for (final locale in ['zh', 'en', 'ru']) {
    test(
      'davezombie reuses the Dave and car puzzle names in $locale',
      () async {
        final narrative =
            jsonDecode(
                  await rootBundle.loadString(
                    'assets/l10n/narrative_$locale.json',
                  ),
                )
                as Map<String, dynamic>;
        final dialogue = (narrative['dialogues'] as List)
            .cast<Map<String, dynamic>>()
            .firstWhere((entry) => entry['id'] == 'S34_060_KLOTSKI_HINT');
        final modeName = (dialogue['title'] as String)
            .split(RegExp(r'[:：]\s*'))
            .last;
        final speaker =
            (dialogue['lines'] as List).cast<Map<String, dynamic>>().firstWhere(
                  (line) =>
                      line['npc'] == 'crazydave' && line['speaker'] is String,
                )['speaker']
                as String;

        expect(
          ResourceNames.lookupWithLocale(locale, 'zombie_davezombie'),
          '$speaker ($modeName)',
        );
        final resources =
            jsonDecode(
                  await rootBundle.loadString(
                    'assets/l10n/resource_$locale.json',
                  ),
                )
                as Map<String, dynamic>;
        final keys = resources.keys.toList();
        final index = keys.indexOf('zombie_davezombie');
        expect(keys[index - 1], 'zombie_dark_wizard_elite');
        expect(keys[index + 1], 'zombie_devils_alien_gargantuar');
      },
    );
  }
}
