import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab1/domain/models/plant.dart';
import 'package:lab1/logic/plants/plants_cubit.dart';
import 'package:lab1/logic/plants/plants_state.dart';
import 'package:lab1/ui/widgets/plant_form_dialog.dart';
import 'package:lab1/ui/widgets/plant_grid.dart';
import 'package:lab1/ui/widgets/status_banners.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _openForm(BuildContext context, [Plant? existing]) async {
    final result = await showPlantFormDialog(context, existing);
    if (result == null || !context.mounted) return;
    final cubit = context.read<PlantsCubit>();
    if (existing == null) {
      await cubit.addPlant(result);
    } else {
      await cubit.updatePlant(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlantsCubit, PlantsState>(
      builder: (context, state) {
        final isMqtt = state is PlantsLoaded
            ? state.isMqttConnected
            : (state is PlantsError && state.isMqttConnected);

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7F6),
          appBar: DashboardAppBar(
            isMqttConnected: isMqtt,
            onRefresh: () => context.read<PlantsCubit>().refresh(),
          ),
          body: _buildBody(context, state),
          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.green.shade600,
            foregroundColor: Colors.white,
            onPressed: () => _openForm(context),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, PlantsState state) {
    if (state is PlantsError) {
      return Column(
        children: [
          OfflineCacheBanner(isOffline: state.isOffline, isFromCache: false),
          Expanded(child: Center(child: Text(state.message))),
        ],
      );
    }
    if (state is! PlantsLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        OfflineCacheBanner(
          isOffline: state.isOffline,
          isFromCache: state.isFromCache,
        ),
        Expanded(
          child: PlantGrid(
            plants: state.plants,
            onEdit: (plant) => _openForm(context, plant),
            onDelete: (id) => context.read<PlantsCubit>().deletePlant(id),
          ),
        ),
      ],
    );
  }
}
