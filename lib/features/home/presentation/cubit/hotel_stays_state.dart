import 'package:equatable/equatable.dart';

import '../../domain/entities/hotel_search_entity.dart';

/// Base state for the Hotel Stays feature.
/// 
/// Extends [Equatable] to ensure value equality across state emissions.
abstract class HotelStaysState extends Equatable {
  const HotelStaysState();

  @override
  List<Object> get props => [];
}

/// Initial state before any data is requested.
class HotelStaysInitial extends HotelStaysState {}

/// Emitted when a hotel stays search is currently in progress.
class HotelStaysLoading extends HotelStaysState {}

/// Emitted when the hotel stays have been successfully fetched.
class HotelStaysLoaded extends HotelStaysState {
  /// The list of retrieved hotel search items.
  final List<HotelSearchItemEntity> hotels;

  const HotelStaysLoaded(this.hotels);

  @override
  List<Object> get props => [hotels];
}

/// Emitted when an error occurs during the hotel stays fetch.
class HotelStaysFailure extends HotelStaysState {
  /// The user-friendly failure message.
  final String failureMsg;

  const HotelStaysFailure(this.failureMsg);

  @override
  List<Object> get props => [failureMsg];
}
