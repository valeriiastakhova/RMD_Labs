import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab1/data/network/api_client.dart';
import 'package:lab1/data/repositories/remote_plant_repository.dart';
import 'package:lab1/data/repositories/shared_prefs_plant_repository.dart';
import 'package:lab1/data/services/mqtt_service.dart';
import 'package:lab1/data/services/network_service.dart';
import 'package:lab1/domain/models/plant.dart';
import 'package:lab1/logic/plants/plants_cubit.dart';
import 'package:lab1/logic/plants/plants_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNetworkService extends NetworkService {
  @override
  Future<bool> hasConnection() async => true;

  @override
  Stream<bool> get onConnectionChange => const Stream<bool>.empty();
}

class _FakeMqttService extends MqttService {
  @override
  Future<void> connect() async {}

  @override
  Stream<bool> get connectionStatusStream => const Stream<bool>.empty();

  @override
  Stream<String> get sensorDataStream => const Stream<String>.empty();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'current_user_email': 'test@example.com',
    });
  });

  test('Plant JSON serialization roundtrip', () {
    const plant = Plant(id: '1', name: 'Фікус', moisture: 55, temperature: 22);
    final restored = Plant.fromJson(plant.toJson());
    expect(restored.name, 'Фікус');
    expect(restored.moisture, 55);
  });

  test('RemotePlantRepository falls back to cache on HTTP 500', () async {
    final cache = SharedPrefsPlantRepository();
    await cache.addPlant(
      const Plant(id: 'c1', name: 'Монстера', moisture: 60, temperature: 23),
    );
    final mockClient = MockClient((_) async => http.Response('Error', 500));
    final repo = RemotePlantRepository(
      api: ApiClient(client: mockClient),
      cache: cache,
    );

    final plants = await repo.getPlants();
    expect(repo.isFromCache, isTrue);
    expect(plants.first.name, 'Монстера');
  });

  test('PlantsCubit loads plants and adds new item reactively', () async {
    final cache = SharedPrefsPlantRepository();
    final mockClient = MockClient((_) async => http.Response('Error', 500));
    final repo = RemotePlantRepository(
      api: ApiClient(client: mockClient),
      cache: cache,
    );
    final cubit = PlantsCubit(repo, _FakeNetworkService(), _FakeMqttService());

    await cubit.loadPlants();
    expect(cubit.state, isA<PlantsLoaded>());

    await cubit.addPlant(
      const Plant(id: '2', name: 'Кактус', moisture: 20, temperature: 26),
    );
    final loaded = cubit.state as PlantsLoaded;
    expect(loaded.plants.any((p) => p.name == 'Кактус'), isTrue);
    await cubit.close();
  });
}
