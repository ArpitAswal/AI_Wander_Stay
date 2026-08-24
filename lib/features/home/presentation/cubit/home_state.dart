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

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<HotelDestinationItemEntity> offers;

  const HomeLoaded(this.offers);

  @override
  List<Object> get props => [offers];
}

class HomeFailure extends HomeState {
  final String message;
  final String query;

  const HomeFailure(this.message, this.query);

  @override
  List<Object> get props => [message, query];
}
