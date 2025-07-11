import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:la/application/locations/locations_cubit.dart';
import 'package:la/presentation/core/theme/la_theme.dart';
import 'package:la/presentation/core/widgets/atoms/import.dart';
import 'package:la/presentation/core/widgets/organisms/import.dart';
import 'package:la/presentation/core/widgets/templates/import.dart';
import 'package:la/presentation/locations/widgets/location_card.dart';
import 'package:la/setup.dart';

class LocationsPage extends StatelessWidget {
  const LocationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LocationsCubit>(
      create: (BuildContext context) {
        return getIt<LocationsCubit>()..init();
      },
      child: BlocBuilder<LocationsCubit, LocationsState>(
        builder: (BuildContext context, LocationsState state) {
          return LaScaffold(
            appBar: const LaAppBar(
              title: 'Locations',
              showBack: false,
            ),
            child: _buildBody(context, state),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, LocationsState state) {
    switch (state.status) {
      case LocationsStatus.initial:
      case LocationsStatus.loading:
        return const Center(
          child: CircularProgressIndicator(),
        );

      case LocationsStatus.loaded:
        if (state.locations.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(LaPaddings.large),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_off,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: LaPaddings.medium),
                  Text(
                    'No locations found',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(LaPaddings.medium),
          itemCount: state.locations.length,
          itemBuilder: (context, index) {
            final location = state.locations[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == state.locations.length - 1 
                    ? 0 
                    : LaPaddings.extraSmall,
              ),
              child: LocationCard(
                location: location,
                onTap: () {
                  // TODO: Navigate to location details
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Tapped on ${location.address}'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
            );
          },
        );

      case LocationsStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(LaPaddings.large),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: LaPaddings.medium),
                Text(
                  'Error loading locations',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: LaPaddings.small),
                  Text(
                    state.errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
                const SizedBox(height: LaPaddings.medium),
                LaButton(
                  text: 'Retry',
                  onTap: () {
                    context.read<LocationsCubit>().init();
                  },
                ),
              ],
            ),
          ),
        );
    }
  }
} 