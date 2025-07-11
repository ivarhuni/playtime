import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:la/application/location_detail/location_detail_cubit.dart';
import 'package:la/presentation/core/widgets/organisms/import.dart';
import 'package:la/presentation/core/widgets/templates/import.dart';
import 'package:la/presentation/location_detail/widgets/location_detail_body.dart';
import 'package:la/setup.dart';

class LocationDetailPage extends StatelessWidget {
  final String locationId;

  const LocationDetailPage({
    super.key,
    required this.locationId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LocationDetailCubit>(
      create: (BuildContext context) {
        return getIt<LocationDetailCubit>()..loadLocation(locationId);
      },
      child: BlocBuilder<LocationDetailCubit, LocationDetailState>(
        builder: (BuildContext context, LocationDetailState state) {
          return LaScaffold(
            appBar: const LaAppBar(
              title: 'Location Details',
              showBack: true,
            ),
            child: LocationDetailBody(locationId: locationId),
          );
        },
      ),
    );
  }
} 