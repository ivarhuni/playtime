import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:la/application/core/base_cubit.dart';
import 'package:la/domain/locations/entities/location.dart';
import 'package:la/domain/locations/entities/location_capability.dart';

part 'location_list_state.dart';

@injectable
class LocationListCubit extends BaseCubit<LocationListState> {
  LocationListCubit() : super(const LocationListState.initial());

  Future<void> init() async {
    emit(const LocationListState.loading());
    
    // Mock location data
    final List<Location> mockLocations = [
      const Location(
        id: '1',
        imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=150&h=150&fit=crop&crop=center',
        address: '123 Oak Park Avenue, Downtown',
        capabilities: {LocationCapability.slide, LocationCapability.swing, LocationCapability.sandbox},
        size: LocationSize.large,
        starRating: 4.8,
      ),
      const Location(
        id: '2',
        imageUrl: 'https://images.unsplash.com/photo-1571019613540-996a10b6c26f?w=150&h=150&fit=crop&crop=center',
        address: '456 Maple Street, Riverside',
        capabilities: {LocationCapability.slide, LocationCapability.swing},
        size: LocationSize.medium,
        starRating: 4.2,
      ),
      const Location(
        id: '3',
        imageUrl: 'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=150&h=150&fit=crop&crop=center',
        address: '789 Pine Road, Hillside',
        capabilities: {LocationCapability.sandbox},
        size: LocationSize.small,
        starRating: 3.9,
      ),
      const Location(
        id: '4',
        imageUrl: 'https://images.unsplash.com/photo-1609205771739-e3b4d6e9bdd1?w=150&h=150&fit=crop&crop=center',
        address: '321 Cedar Boulevard, Westside',
        capabilities: {LocationCapability.slide, LocationCapability.swing, LocationCapability.sandbox},
        size: LocationSize.large,
        starRating: 4.6,
      ),
      const Location(
        id: '5',
        imageUrl: 'https://images.unsplash.com/photo-1551698618-1dfe5d97d256?w=150&h=150&fit=crop&crop=center',
        address: '654 Birch Lane, Northside',
        capabilities: {LocationCapability.swing},
        size: LocationSize.small,
        starRating: 4.1,
      ),
    ];
    
    // Simulate loading delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    emit(LocationListState.loaded(mockLocations));
  }
} 