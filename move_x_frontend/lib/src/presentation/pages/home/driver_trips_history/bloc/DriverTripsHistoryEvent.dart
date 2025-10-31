abstract class DriverTripsHistoryEvent {}

class LoadDriverTripsHistory extends DriverTripsHistoryEvent {}

class CancelTrip extends DriverTripsHistoryEvent {
  final String tripId;

  CancelTrip(this.tripId);
}

class LoadDriverTripsHistoryStatistics extends DriverTripsHistoryEvent {}

class FilterTripsByStatus extends DriverTripsHistoryEvent {
  final String? status;

  FilterTripsByStatus({this.status});
}
