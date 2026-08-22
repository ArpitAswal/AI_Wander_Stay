part of 'home_cubit.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

class HomeInitial extends HomeState {}

/// Emitted while checking or requesting location permissions.
class HomeLocationRequested extends HomeState {}

/// Emitted while location is deniedForever and need location permissions.
class HomeLocationDenied extends HomeState {}

/// Emitted while fetching stay results from the Amadeus backend.
class HomeLoading extends HomeState {
  final String query;

  const HomeLoading(this.query);

  @override
  List<Object> get props => [query];
}

class HomeLoaded extends HomeState {
  final List<HotelDestinationItemEntity> offers;

  final String query;

  const HomeLoaded(this.offers, this.query);

  @override
  List<Object> get props => [offers, query];
}

class HomeFailure extends HomeState {
  final String message;

  final String query;

  const HomeFailure(this.message, this.query);

  @override
  List<Object> get props => [message, query];
}
