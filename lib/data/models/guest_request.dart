import 'package:equatable/equatable.dart';

/// Guest parking request status
enum GuestRequestStatus {
  pending,
  approved,
  active,
  completed,
  rejected,
  cancelled,
}

/// Guest parking request model
class GuestRequest extends Equatable {
  final String id;
  final String userId;
  final String guestName;
  final String guestPhone;
  final String vehicleMake;
  final String vehicleModel;
  final String vehicleLicensePlate;
  final DateTime requestedFor;
  final Duration? duration;
  final GuestRequestStatus status;
  final String? notes;
  final String? approvalCode;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const GuestRequest({
    required this.id,
    required this.userId,
    required this.guestName,
    required this.guestPhone,
    required this.vehicleMake,
    required this.vehicleModel,
    required this.vehicleLicensePlate,
    required this.requestedFor,
    this.duration,
    required this.status,
    this.notes,
    this.approvalCode,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isActive => status == GuestRequestStatus.active;
  bool get isPending => status == GuestRequestStatus.pending;
  bool get isApproved => status == GuestRequestStatus.approved;

  factory GuestRequest.fromJson(Map<String, dynamic> json) {
    return GuestRequest(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['user_id'] ?? '',
      guestName: json['guest_name'] ?? '',
      guestPhone: json['guest_phone'] ?? '',
      vehicleMake: json['vehicle_make'] ?? '',
      vehicleModel: json['vehicle_model'] ?? '',
      vehicleLicensePlate: json['vehicle_license_plate'] ?? '',
      requestedFor: json['requested_for'] != null
          ? DateTime.parse(json['requested_for'])
          : DateTime.now(),
      duration: json['duration'] != null
          ? Duration(minutes: json['duration'])
          : null,
      status: _parseStatus(json['status']),
      notes: json['notes'],
      approvalCode: json['approval_code'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  static GuestRequestStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return GuestRequestStatus.pending;
      case 'approved':
        return GuestRequestStatus.approved;
      case 'active':
        return GuestRequestStatus.active;
      case 'completed':
        return GuestRequestStatus.completed;
      case 'rejected':
        return GuestRequestStatus.rejected;
      case 'cancelled':
        return GuestRequestStatus.cancelled;
      default:
        return GuestRequestStatus.pending;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'guest_name': guestName,
      'guest_phone': guestPhone,
      'vehicle_make': vehicleMake,
      'vehicle_model': vehicleModel,
      'vehicle_license_plate': vehicleLicensePlate,
      'requested_for': requestedFor.toIso8601String(),
      'duration': duration?.inMinutes,
      'status': status.name,
      'notes': notes,
      'approval_code': approvalCode,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  GuestRequest copyWith({
    String? id,
    String? userId,
    String? guestName,
    String? guestPhone,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleLicensePlate,
    DateTime? requestedFor,
    Duration? duration,
    GuestRequestStatus? status,
    String? notes,
    String? approvalCode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return GuestRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      guestName: guestName ?? this.guestName,
      guestPhone: guestPhone ?? this.guestPhone,
      vehicleMake: vehicleMake ?? this.vehicleMake,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleLicensePlate: vehicleLicensePlate ?? this.vehicleLicensePlate,
      requestedFor: requestedFor ?? this.requestedFor,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      approvalCode: approvalCode ?? this.approvalCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        guestName,
        guestPhone,
        vehicleMake,
        vehicleModel,
        vehicleLicensePlate,
        requestedFor,
        duration,
        status,
        notes,
        approvalCode,
        createdAt,
        updatedAt,
      ];
}
