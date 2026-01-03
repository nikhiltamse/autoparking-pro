import 'package:equatable/equatable.dart';
import 'vehicle.dart';

/// Parking session status
enum ParkingStatus {
  active,
  retrieving,
  completed,
  cancelled,
}

/// Retrieval status
enum RetrievalStatus {
  none,
  requested,
  inProgress,
  ready,
}

/// Parking session model
class ParkingSession extends Equatable {
  final String id;
  final String userId;
  final Vehicle vehicle;
  final String slotNumber;
  final DateTime startTime;
  final DateTime? endTime;
  final DateTime? scheduledRetrievalTime;
  final ParkingStatus status;
  final RetrievalStatus retrievalStatus;
  final double? totalCost;
  final String? qrCode;
  final Map<String, dynamic>? metadata;

  const ParkingSession({
    required this.id,
    required this.userId,
    required this.vehicle,
    required this.slotNumber,
    required this.startTime,
    this.endTime,
    this.scheduledRetrievalTime,
    required this.status,
    this.retrievalStatus = RetrievalStatus.none,
    this.totalCost,
    this.qrCode,
    this.metadata,
  });

  Duration get elapsedTime {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  bool get isActive => status == ParkingStatus.active;
  bool get isRetrieving => retrievalStatus != RetrievalStatus.none;

  factory ParkingSession.fromJson(Map<String, dynamic> json) {
    return ParkingSession(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['user_id'] ?? '',
      vehicle: Vehicle.fromJson(json['vehicle'] ?? {}),
      slotNumber: json['slot_number'] ?? '',
      startTime: json['start_time'] != null
          ? DateTime.parse(json['start_time'])
          : DateTime.now(),
      endTime: json['end_time'] != null ? DateTime.parse(json['end_time']) : null,
      scheduledRetrievalTime: json['scheduled_retrieval_time'] != null
          ? DateTime.parse(json['scheduled_retrieval_time'])
          : null,
      status: _parseStatus(json['status']),
      retrievalStatus: _parseRetrievalStatus(json['retrieval_status']),
      totalCost: json['total_cost']?.toDouble(),
      qrCode: json['qr_code'],
      metadata: json['metadata'],
    );
  }

  static ParkingStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'active':
        return ParkingStatus.active;
      case 'retrieving':
        return ParkingStatus.retrieving;
      case 'completed':
        return ParkingStatus.completed;
      case 'cancelled':
        return ParkingStatus.cancelled;
      default:
        return ParkingStatus.active;
    }
  }

  static RetrievalStatus _parseRetrievalStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'requested':
        return RetrievalStatus.requested;
      case 'in_progress':
      case 'inprogress':
        return RetrievalStatus.inProgress;
      case 'ready':
        return RetrievalStatus.ready;
      default:
        return RetrievalStatus.none;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'vehicle': vehicle.toJson(),
      'slot_number': slotNumber,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'scheduled_retrieval_time': scheduledRetrievalTime?.toIso8601String(),
      'status': status.name,
      'retrieval_status': retrievalStatus.name,
      'total_cost': totalCost,
      'qr_code': qrCode,
      'metadata': metadata,
    };
  }

  ParkingSession copyWith({
    String? id,
    String? userId,
    Vehicle? vehicle,
    String? slotNumber,
    DateTime? startTime,
    DateTime? endTime,
    DateTime? scheduledRetrievalTime,
    ParkingStatus? status,
    RetrievalStatus? retrievalStatus,
    double? totalCost,
    String? qrCode,
    Map<String, dynamic>? metadata,
  }) {
    return ParkingSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      vehicle: vehicle ?? this.vehicle,
      slotNumber: slotNumber ?? this.slotNumber,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      scheduledRetrievalTime: scheduledRetrievalTime ?? this.scheduledRetrievalTime,
      status: status ?? this.status,
      retrievalStatus: retrievalStatus ?? this.retrievalStatus,
      totalCost: totalCost ?? this.totalCost,
      qrCode: qrCode ?? this.qrCode,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        vehicle,
        slotNumber,
        startTime,
        endTime,
        scheduledRetrievalTime,
        status,
        retrievalStatus,
        totalCost,
        qrCode,
        metadata,
      ];
}
