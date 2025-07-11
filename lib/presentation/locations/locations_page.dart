import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:la/application/locations/locations_cubit.dart';
import 'package:la/presentation/core/widgets/organisms/import.dart';
import 'package:la/presentation/core/widgets/templates/import.dart';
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
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '👋 Hello World!',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Welcome to the Locations feature',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 24),
                    Text(
                      '📍 This is where location-related functionality will be implemented',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
} 