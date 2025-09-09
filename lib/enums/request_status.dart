enum RequestStatus {
  draft,
  pending,
  underReview,
  estimateProvided,
  accepted,
  rejected,
  cancelled,
  ordered, // Added missing status
}

extension RequestStatusExtension on RequestStatus {
  String get asString {
    switch (this) {
      case RequestStatus.draft:
        return 'Draft';
      case RequestStatus.pending:
        return 'Pending';
      case RequestStatus.underReview:
        return 'Under Review';
      case RequestStatus.estimateProvided:
        return 'Estimate Provided';
      case RequestStatus.accepted:
        return 'Accepted';
      case RequestStatus.rejected:
        return 'Rejected';
      case RequestStatus.cancelled:
        return 'Cancelled';
      case RequestStatus.ordered:
        return 'Ordered';
    }
  }
}

extension RequestStatusFromString on String {
  RequestStatus get toRequestStatus {
    switch (this) {
      case 'draft':
        return RequestStatus.draft;
      case 'pending':
        return RequestStatus.pending;
      case 'underReview':
        return RequestStatus.underReview;
      case 'estimate_provided':
        return RequestStatus.estimateProvided;
      case 'accepted':
        return RequestStatus.accepted;
      case 'rejected':
        return RequestStatus.rejected;
      case 'cancelled':
        return RequestStatus.cancelled;
      case 'ordered':
        return RequestStatus.ordered;
      default:
        throw ArgumentError('Invalid RequestStatus string: $this');
    }
  }
}
