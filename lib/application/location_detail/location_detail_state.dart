part of 'location_detail_cubit.dart';

enum LocationDetailStatus {
  initial,
  loading,
  loaded,
  error,
}

class LocationDetailState extends Equatable {
  final LocationDetailStatus status;
  final Location? location;
  final String? errorMessage;

  const LocationDetailState._({
    required this.status,
    this.location,
    this.errorMessage,
  });

  const LocationDetailState.initial() : this._(status: LocationDetailStatus.initial);

  const LocationDetailState.loading() : this._(status: LocationDetailStatus.loading);

  const LocationDetailState.loaded(Location location) : this._(
    status: LocationDetailStatus.loaded,
    location: location,
  );

  const LocationDetailState.error(String message) : this._(
    status: LocationDetailStatus.error,
    errorMessage: message,
  );

  @override
  List<Object?> get props => [status, location, errorMessage];
} 