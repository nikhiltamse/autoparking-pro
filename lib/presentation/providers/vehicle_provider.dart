import 'package:flutter/foundation.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../../data/models/vehicle.dart';
import '../../data/services/api_service.dart';

/// Vehicle provider state
enum VehicleState {
  initial,
  loading,
  loaded,
  error,
}

/// Vehicle management provider
class VehicleProvider with ChangeNotifier {
  final ApiService _apiService;

  VehicleState _state = VehicleState.initial;
  List<Vehicle> _vehicles = [];
  Vehicle? _defaultVehicle;
  String? _errorMessage;

  VehicleProvider({required ApiService apiService})
      : _apiService = apiService;

  // Getters
  VehicleState get state => _state;
  List<Vehicle> get vehicles => _vehicles;
  Vehicle? get defaultVehicle => _defaultVehicle;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == VehicleState.loading;
  bool get hasVehicles => _vehicles.isNotEmpty;

  /// Load all vehicles
  Future<void> loadVehicles() async {
    try {
      _setState(VehicleState.loading);
      
      final response = await _apiService.get(ApiEndpoints.vehicles);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['vehicles'] ?? response.data;
        _vehicles = data.map((json) => Vehicle.fromJson(json)).toList();
        
        // Find default vehicle
        _defaultVehicle = _vehicles.firstWhere(
          (v) => v.isDefault,
          orElse: () => _vehicles.isNotEmpty ? _vehicles.first : null as Vehicle,
        );
        
        _errorMessage = null;
        _setState(VehicleState.loaded);
      } else {
        throw NetworkException('Failed to load vehicles');
      }
    } on AppException catch (e) {
      _errorMessage = e.message;
      _setState(VehicleState.error);
    } catch (e) {
      _errorMessage = 'Failed to load vehicles';
      _setState(VehicleState.error);
    }
  }

  /// Add new vehicle
  Future<bool> addVehicle({
    required String make,
    required String model,
    required String color,
    required String licensePlate,
    String? year,
    bool isDefault = false,
  }) async {
    try {
      final response = await _apiService.post(
        ApiEndpoints.vehicles,
        data: {
          'make': make,
          'model': model,
          'color': color,
          'license_plate': licensePlate,
          'year': year,
          'is_default': isDefault,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final vehicle = Vehicle.fromJson(response.data['vehicle'] ?? response.data);
        _vehicles.add(vehicle);
        
        if (isDefault || _defaultVehicle == null) {
          _defaultVehicle = vehicle;
        }
        
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to add vehicle';
      notifyListeners();
      return false;
    }
  }

  /// Update vehicle
  Future<bool> updateVehicle(String vehicleId, Map<String, dynamic> updates) async {
    try {
      final response = await _apiService.put(
        ApiEndpoints.vehicleById(vehicleId),
        data: updates,
      );

      if (response.statusCode == 200) {
        final updatedVehicle = Vehicle.fromJson(response.data['vehicle'] ?? response.data);
        final index = _vehicles.indexWhere((v) => v.id == vehicleId);
        
        if (index != -1) {
          _vehicles[index] = updatedVehicle;
          
          if (updatedVehicle.isDefault) {
            _defaultVehicle = updatedVehicle;
          }
          
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to update vehicle';
      notifyListeners();
      return false;
    }
  }

  /// Delete vehicle
  Future<bool> deleteVehicle(String vehicleId) async {
    try {
      final response = await _apiService.delete(
        ApiEndpoints.vehicleById(vehicleId),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        _vehicles.removeWhere((v) => v.id == vehicleId);
        
        if (_defaultVehicle?.id == vehicleId) {
          _defaultVehicle = _vehicles.isNotEmpty ? _vehicles.first : null;
        }
        
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to delete vehicle';
      notifyListeners();
      return false;
    }
  }

  /// Set default vehicle
  Future<bool> setDefaultVehicle(String vehicleId) async {
    try {
      final success = await updateVehicle(vehicleId, {'is_default': true});
      if (success) {
        _defaultVehicle = _vehicles.firstWhere((v) => v.id == vehicleId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  /// Get vehicle by ID
  Vehicle? getVehicleById(String vehicleId) {
    try {
      return _vehicles.firstWhere((v) => v.id == vehicleId);
    } catch (e) {
      return null;
    }
  }

  void _setState(VehicleState newState) {
    _state = newState;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
