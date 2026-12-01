import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab1/data/repositories/remote_plant_repository.dart';
import 'package:lab1/data/services/mqtt_service.dart';
import 'package:lab1/data/services/network_service.dart';
import 'package:lab1/domain/models/plant.dart';
import 'package:lab1/domain/repositories/i_plant_repository.dart';
import 'package:lab1/logic/plants/plants_state.dart';

class PlantsCubit extends Cubit<PlantsState> {
  final IPlantRepository _plantRepository;
  final NetworkService _networkService;
  final MqttService _mqttService;

  StreamSubscription<bool>? _netSub;
  StreamSubscription<bool>? _mqttStatusSub;
  StreamSubscription<String>? _mqttDataSub;
  bool _isOffline = false;
  bool _isMqttConnected = false;

  PlantsCubit(this._plantRepository, this._networkService, this._mqttService)
    : super(const PlantsInitial());

  Future<void> init() async {
    _isOffline = !await _networkService.hasConnection();
    _listenStreams();
    await loadPlants();
    if (!_isOffline) {
      await _mqttService.connect();
    }
  }

  void _listenStreams() {
    _netSub = _networkService.onConnectionChange.listen((online) {
      _isOffline = !online;
      final current = state;
      if (current is PlantsLoaded) {
        emit(current.copyWith(isOffline: _isOffline));
      }
      if (online) {
        loadPlants(showLoading: false);
        if (!_isMqttConnected) _mqttService.connect();
      }
    });

    _mqttStatusSub = _mqttService.connectionStatusStream.listen((connected) {
      _isMqttConnected = connected;
      final current = state;
      if (current is PlantsLoaded) {
        emit(current.copyWith(isMqttConnected: connected));
      }
    });

    _mqttDataSub = _mqttService.sensorDataStream.listen((payload) async {
      final current = state;
      if (current is! PlantsLoaded) return;
      final updated = MqttService.applyTelemetryToPlants(
        current.plants,
        payload,
      );
      if (updated != null) {
        await updatePlant(updated);
      }
    });
  }

  Future<void> loadPlants({bool showLoading = true}) async {
    if (showLoading || state is! PlantsLoaded) {
      emit(const PlantsLoading());
    }
    try {
      final plants = await _plantRepository.getPlants();
      final repo = _plantRepository;
      final fromCache = repo is RemotePlantRepository && repo.isFromCache;
      emit(
        PlantsLoaded(
          plants: List.unmodifiable(plants),
          isOffline: _isOffline,
          isFromCache: fromCache,
          isMqttConnected: _isMqttConnected,
        ),
      );
    } catch (_) {
      emit(
        PlantsError(
          message: 'Не вдалося завантажити список рослин',
          isOffline: _isOffline,
          isMqttConnected: _isMqttConnected,
        ),
      );
    }
  }

  Future<void> refresh() async {
    await loadPlants();
    if (!_isOffline && !_isMqttConnected) {
      await _mqttService.connect();
    }
  }

  Future<void> addPlant(Plant plant) async {
    await _plantRepository.addPlant(plant);
    await loadPlants(showLoading: false);
  }

  Future<void> updatePlant(Plant plant) async {
    await _plantRepository.updatePlant(plant);
    await loadPlants(showLoading: false);
  }

  Future<void> deletePlant(String id) async {
    await _plantRepository.deletePlant(id);
    await loadPlants(showLoading: false);
  }

  @override
  Future<void> close() async {
    await _netSub?.cancel();
    await _mqttStatusSub?.cancel();
    await _mqttDataSub?.cancel();
    return super.close();
  }
}
