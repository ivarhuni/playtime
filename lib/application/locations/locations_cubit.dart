import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:la/application/core/base_cubit.dart';

part 'locations_state.dart';

@injectable
class LocationsCubit extends BaseCubit<LocationsState> {
  LocationsCubit() : super(const LocationsState.initial());

  Future<void> init() async {
    // TODO: Initialize locations feature
  }
}