import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:la/application/core/base_cubit.dart';
import 'package:la/domain/locations/entities/location.dart';
import 'package:la/domain/locations/entities/location_capability.dart';

part 'location_detail_state.dart';

@injectable
class LocationDetailCubit extends BaseCubit<LocationDetailState> {
  LocationDetailCubit() : super(const LocationDetailState.initial());

  Future<void> loadLocation(String locationId) async {
    emit(const LocationDetailState.loading());
    
    try {
      // TODO: In a real app, this would fetch from a repository
      // For now, simulate loading with mock data
      await Future.delayed(const Duration(milliseconds: 300));
      
      // Mock location data (in real app, fetch by ID from repository)
      const Location location = Location(
        id: '1',
        imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400&h=300&fit=crop&crop=center',
        address: '123 Oak Park Avenue, Downtown',
        capabilities: {LocationCapability.slide, LocationCapability.swing, LocationCapability.sandbox},
        size: LocationSize.large,
        starRating: 4.8,
      );
      
      emit(LocationDetailState.loaded(location));
    } catch (error) {
      emit(LocationDetailState.error('Failed to load location details'));
    }
  }
} 