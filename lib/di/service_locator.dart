import 'package:get_it/get_it.dart';
import 'package:lab1/data/network/api_client.dart';
import 'package:lab1/data/repositories/remote_auth_repository.dart';
import 'package:lab1/data/repositories/remote_plant_repository.dart';
import 'package:lab1/data/repositories/shared_prefs_auth_repository.dart';
import 'package:lab1/data/repositories/shared_prefs_plant_repository.dart';
import 'package:lab1/data/services/mqtt_service.dart';
import 'package:lab1/data/services/network_service.dart';
import 'package:lab1/domain/repositories/i_auth_repository.dart';
import 'package:lab1/domain/repositories/i_plant_repository.dart';
import 'package:lab1/logic/auth/auth_cubit.dart';
import 'package:lab1/logic/plants/plants_cubit.dart';

final GetIt sl = GetIt.instance;

void setupLocator() {
  if (sl.isRegistered<ApiClient>()) return;

  sl.registerLazySingleton<ApiClient>(ApiClient.new);
  sl.registerLazySingleton<NetworkService>(NetworkService.new);
  sl.registerLazySingleton<MqttService>(MqttService.new);

  sl.registerLazySingleton<SharedPrefsAuthRepository>(
    SharedPrefsAuthRepository.new,
  );
  sl.registerLazySingleton<SharedPrefsPlantRepository>(
    SharedPrefsPlantRepository.new,
  );

  sl.registerLazySingleton<IAuthRepository>(
    () => RemoteAuthRepository(api: sl(), cache: sl()),
  );
  sl.registerLazySingleton<IPlantRepository>(
    () => RemotePlantRepository(api: sl(), cache: sl()),
  );

  sl.registerFactory<AuthCubit>(() => AuthCubit(sl(), sl()));
  sl.registerFactory<PlantsCubit>(() => PlantsCubit(sl(), sl(), sl()));
}
