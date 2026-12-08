import 'package:equatable/equatable.dart';
import 'package:lab1/domain/models/plant.dart';

abstract class PlantsState extends Equatable {
  const PlantsState();

  @override
  List<Object?> get props => [];
}

class PlantsInitial extends PlantsState {
  const PlantsInitial();
}

class PlantsLoading extends PlantsState {
  const PlantsLoading();
}

class PlantsLoaded extends PlantsState {
  final List<Plant> plants;
  final bool isOffline;
  final bool isFromCache;
  final bool isMqttConnected;

  const PlantsLoaded({
    required this.plants,
    this.isOffline = false,
    this.isFromCache = false,
    this.isMqttConnected = false,
  });

  PlantsLoaded copyWith({
    List<Plant>? plants,
    bool? isOffline,
    bool? isFromCache,
    bool? isMqttConnected,
  }) {
    return PlantsLoaded(
      plants: plants ?? this.plants,
      isOffline: isOffline ?? this.isOffline,
      isFromCache: isFromCache ?? this.isFromCache,
      isMqttConnected: isMqttConnected ?? this.isMqttConnected,
    );
  }

  @override
  List<Object?> get props => [plants, isOffline, isFromCache, isMqttConnected];
}

class PlantsError extends PlantsState {
  final String message;
  final bool isOffline;
  final bool isMqttConnected;

  const PlantsError({
    required this.message,
    this.isOffline = false,
    this.isMqttConnected = false,
  });

  @override
  List<Object?> get props => [message, isOffline, isMqttConnected];
}
