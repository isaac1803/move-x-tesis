abstract class CompanyTripsHistoryEvent {}

class LoadCompanyTripsHistory extends CompanyTripsHistoryEvent {}

class CancelTrip extends CompanyTripsHistoryEvent {
  final String tripId;

  CancelTrip(this.tripId);
}

class LoadCompanyTripsHistoryStatistics extends CompanyTripsHistoryEvent {}

class FilterTripsByStatus extends CompanyTripsHistoryEvent {
  final String? status;

  FilterTripsByStatus({this.status});
}
