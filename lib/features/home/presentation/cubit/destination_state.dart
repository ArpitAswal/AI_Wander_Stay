part of 'destination_cubit.dart';

abstract class HomeDestinationState extends Equatable {
  const HomeDestinationState();

  @override
  List<Object> get props => [];
}

class HomeInitial extends HomeDestinationState {}

/// Emitted while checking or requesting location permissions.
class HomeLocationRequested extends HomeDestinationState {}

/// Emitted while location is deniedForever and need location permissions.
class HomeLocationDenied extends HomeDestinationState {}

class HomeLoading extends HomeDestinationState {}

class HomeLoaded extends HomeDestinationState {
  final List<HotelDestinationItemEntity> offers;

  const HomeLoaded(this.offers);

  @override
  List<Object> get props => [offers];
}

class HomeFailure extends HomeDestinationState {
  final String message;
  final String query;

  const HomeFailure(this.message, this.query);

  @override
  List<Object> get props => [message, query];
}
