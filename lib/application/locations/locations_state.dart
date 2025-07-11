part of 'locations_cubit.dart';

enum LocationsStatus {
  initial,
  loading,
  loaded,
  error,
}

class LocationsState extends Equatable {
  final LocationsStatus status;
  final List<Location> locations;
  final String? errorMessage;

  const LocationsState._({
    required this.status,
    this.locations = const [],
    this.errorMessage,
  });

  const LocationsState.initial() : this._(status: LocationsStatus.initial);

  const LocationsState.loading() : this._(status: LocationsStatus.loading);

  const LocationsState.loaded(List<Location> locations) : this._(
    status: LocationsStatus.loaded,
    locations: locations,
  );

  const LocationsState.error(String message) : this._(
    status: LocationsStatus.error,
    errorMessage: message,
  );

  @override
  List<Object?> get props => [status, locations, errorMessage];
} 