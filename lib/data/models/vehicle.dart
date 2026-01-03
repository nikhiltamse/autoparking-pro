import 'package:equatable/equatable.dart';

/// Vehicle model
class Vehicle extends Equatable {
  final String id;
  final String userId;
  final String make;
  final String model;
  final String color;
  final String licensePlate;
  final String? year;
  final String? imageUrl;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Vehicle({
    required this.id,
    required this.userId,
    required this.make,
    required this.model,
    required this.color,
    required this.licensePlate,
    this.year,
    this.imageUrl,
    this.isDefault = false,
    required this.createdAt,
    this.updatedAt,
  });

  String get displayName => '$make $model';
  String get fullName => '$year $make $model';

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['user_id'] ?? '',
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      color: json['color'] ?? '',
      licensePlate: json['license_plate'] ?? '',
      year: json['year'],
      imageUrl: json['image_url'],
      isDefault: json['is_default'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'make': make,
      'model': model,
      'color': color,
      'license_plate': licensePlate,
      'year': year,
      'image_url': imageUrl,
      'is_default': isDefault,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Vehicle copyWith({
    String? id,
    String? userId,
    String? make,
    String? model,
    String? color,
    String? licensePlate,
    String? year,
    String? imageUrl,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      make: make ?? this.make,
      model: model ?? this.model,
      color: color ?? this.color,
      licensePlate: licensePlate ?? this.licensePlate,
      year: year ?? this.year,
      imageUrl: imageUrl ?? this.imageUrl,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        make,
        model,
        color,
        licensePlate,
        year,
        imageUrl,
        isDefault,
        createdAt,
        updatedAt,
      ];
}
