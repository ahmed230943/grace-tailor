class PickupRequest {
  final int? id;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String requestType; // 'sewing_request' or 'manual'
  final int? relatedBookingId; // If linked to a booking
  final String pickupAddress;
  final String? trackingNumber;
  final String? courierName;
  final String status; // 'pending', 'accepted', 'completed', 'rejected'
  final double charges;
  final String? notes;
  final DateTime requestedDate;
  final DateTime? completedDate;
  final DateTime createdAt;

  PickupRequest({
    this.id,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.requestType,
    this.relatedBookingId,
    required this.pickupAddress,
    this.trackingNumber,
    this.courierName,
    this.status = 'pending',
    required this.charges,
    this.notes,
    required this.requestedDate,
    this.completedDate,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  PickupRequest copyWith({
    int? id,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? requestType,
    int? relatedBookingId,
    String? pickupAddress,
    String? trackingNumber,
    String? courierName,
    String? status,
    double? charges,
    String? notes,
    DateTime? requestedDate,
    DateTime? completedDate,
    DateTime? createdAt,
  }) {
    return PickupRequest(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      requestType: requestType ?? this.requestType,
      relatedBookingId: relatedBookingId ?? this.relatedBookingId,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      courierName: courierName ?? this.courierName,
      status: status ?? this.status,
      charges: charges ?? this.charges,
      notes: notes ?? this.notes,
      requestedDate: requestedDate ?? this.requestedDate,
      completedDate: completedDate ?? this.completedDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

