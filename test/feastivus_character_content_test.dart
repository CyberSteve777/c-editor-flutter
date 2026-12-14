import 'dart:convert';

import 'package:c_editor/data/repository/plant_repository.dart';
import 'package:c_editor/data/repository/zombie_repository.dart';
import 'package:c_editor/data/repository/zombie_properties_repository.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Future.wait([
      PlantRepository().init(),
      ZombieRepository().init(),
      ZombiePropertiesRepository.init(),
      ResourceNames.ensureLoaded(),
    ]);
  });

  test(
    'Sweep Heather is selectable with its own icon and localized names',
    () async {
      final plant = PlantRepository().allPlants.singleWhere(
        (p) => p.id == 'heatherbot',
      );
      expect(plant.name, 'plant_heatherbot');
      expect(ResourceNames.lookupWithLocale('zh', plant.name), '扫地岩须');
      expect(ResourceNames.lookupWithLocale('en', plant.name), 'Sweep Heather');
      expect(
        ResourceNames.lookupWithLocale('ru', plant.name),
        isNot(plant.name),
      );
      expect(
        (await rootBundle.load(
          'assets/images/plants/icon_heatherbot.webp',
        )).lengthInBytes,
        greaterThan(0),
      );
      final reference =
          jsonDecode(
                await rootBundle.loadString('assets/reference/PlantTypes.json'),
              )
              as Map;
      final entry = (reference['objects'] as List).singleWhere(
        (entry) => (entry['aliases'] as List?)?.contains('heatherbot') == true,
      );
      expect(entry['objdata']['TypeName'], 'heatherbot');
      expect(
        entry['objdata']['Properties'],
        'RTID(HeatherbotDefault@PropertySheets)',
      );
    },
  );

  for (final (id, zh, en) in [
    ('zombie_Camps', '坎卜斯僵尸', 'Krampus Zombie'),
    ('zombie_snow_maker', '造雪机僵尸', 'Snowmaker Zombie'),
    ('snow_ball', '滚雪球僵尸的雪球', "Snowball Roller's Snowball"),
    (
      'fairy_tale_armed_gargantuar_Elite',
      '圣诞节近卫巨人僵尸',
      'Feastivus Guard-gantuar',
    ),
  ]) {
    test(
      '$id retains its native codename and resolves reference properties',
      () async {
        final zombie = ZombieRepository().allZombies.singleWhere(
          (z) => z.id == id,
        );
        expect(zombie.name, 'zombie_$id');
        expect(ResourceNames.lookupWithLocale('zh', zombie.name), zh);
        expect(ResourceNames.lookupWithLocale('en', zombie.name), en);
        expect(
          ResourceNames.lookupWithLocale('ru', zombie.name),
          isNot(zombie.name),
        );
        expect(ZombiePropertiesRepository.getTypeNameByAlias(id), id);
        expect(ZombiePropertiesRepository.hasResolvedPropertySheet(id), isTrue);
        expect(
          ZombiePropertiesRepository.getOriginalTypeObject(
            id,
          )!.objData['TypeName'],
          id,
        );
        expect(zombie.tags, contains(ZombieTag.festival2));
        if (id == 'fairy_tale_armed_gargantuar_Elite') {
          expect(zombie.tags, contains(ZombieTag.gargantuar));
          expect(zombie.tags, isNot(contains(ZombieTag.elite)));
        }
        expect(
          (await rootBundle.load(
            'assets/images/zombies/${zombie.icon}',
          )).lengthInBytes,
          greaterThan(0),
        );
      },
    );
  }
}
