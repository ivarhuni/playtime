import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:la/application/location_detail/location_detail_cubit.dart';
import 'package:la/presentation/core/theme/la_theme.dart';
import 'package:la/presentation/core/widgets/atoms/import.dart';

class LocationDetailBody extends StatelessWidget {
  final String locationId;

  const LocationDetailBody({
    super.key,
    required this.locationId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationDetailCubit, LocationDetailState>(
      builder: (BuildContext context, LocationDetailState state) {
        switch (state.status) {
          case LocationDetailStatus.initial:
          case LocationDetailStatus.loading:
            return const Center(
              child: CircularProgressIndicator(),
            );

          case LocationDetailStatus.loaded:
            if (state.location == null) {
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
                        'Location not found',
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

            // TODO: Implement detailed location view
            return Padding(
              padding: const EdgeInsets.all(LaPaddings.large),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.construction,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: LaPaddings.medium),
                    const Text(
                      'Location Details',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: LaPaddings.small),
                    Text(
                      'Location ID: $locationId',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: LaPaddings.small),
                    if (state.location != null)
                      Text(
                        'Address: ${state.location!.address}',
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    const SizedBox(height: LaPaddings.large),
                    const Text(
                      'Detailed view coming soon!',
                      style: TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            );

          case LocationDetailStatus.error:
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
                    const Text(
                      'Error loading location',
                      style: TextStyle(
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
                        context.read<LocationDetailCubit>().loadLocation(locationId);
                      },
                    ),
                  ],
                ),
              ),
            );
        }
      },
    );
  }
} 