import 'package:flutter/foundation.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../../data/models/parking_session.dart';
import '../../data/services/api_service.dart';

/// Parking provider state
enum ParkingState {
  initial,
  loading,
  loaded,
  error,
}

/// Parking session management provider
class ParkingProvider with ChangeNotifier {
  final ApiService _apiService;

  ParkingState _state = ParkingState.initial;
  List<ParkingSession> _activeSessions = [];
  List<ParkingSession> _pastSessions = [];
  String? _errorMessage;

  ParkingProvider({required ApiService apiService})
      : _apiService = apiService;

  // Getters
  ParkingState get state => _state;
  List<ParkingSession> get activeSessions => _activeSessions;
  List<ParkingSession> get pastSessions => _pastSessions;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == ParkingState.loading;
  bool get hasActiveSessions => _activeSessions.isNotEmpty;

  /// Load active parking sessions
  Future<void> loadActiveSessions() async {
    try {
      _setState(ParkingState.loading);
      
      final response = await _apiService.get(
        ApiEndpoints.parkingSessions,
        queryParameters: {'status': 'active'},
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['sessions'] ?? response.data;
        _activeSessions = data
            .map((json) => ParkingSession.fromJson(json))
            .where((session) => session.isActive)
            .toList();
        
        _errorMessage = null;
        _setState(ParkingState.loaded);
      } else {
        throw NetworkException('Failed to load parking sessions');
      }
    } on AppException catch (e) {
      _errorMessage = e.message;
      _setState(ParkingState.error);
    } catch (e) {
      _errorMessage = 'Failed to load parking sessions';
      _setState(ParkingState.error);
    }
  }

  /// Load parking history
  Future<void> loadParkingHistory() async {
    try {
      final response = await _apiService.get(
        ApiEndpoints.parkingSessions,
        queryParameters: {'status': 'completed'},
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['sessions'] ?? response.data;
        _pastSessions = data
            .map((json) => ParkingSession.fromJson(json))
            .toList();
        
        notifyListeners();
      }
    } catch (e) {
      // Silent fail for history
    }
  }

  /// Start parking session
  Future<ParkingSession?> startParkingSession(String vehicleId) async {
    try {
      final response = await _apiService.post(
        ApiEndpoints.parkingSessions,
        data: {'vehicle_id': vehicleId},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final session = ParkingSession.fromJson(
          response.data['session'] ?? response.data,
        );
        _activeSessions.add(session);
        notifyListeners();
        return session;
      }
      return null;
    } catch (e) {
      _errorMessage = 'Failed to start parking session';
      notifyListeners();
      return null;
    }
  }

  /// Request vehicle retrieval
  Future<bool> requestRetrieval(String sessionId) async {
    try {
      final response = await _apiService.post(
        ApiEndpoints.retrieveSession(sessionId),
      );

      if (response.statusCode == 200) {
        final updatedSession = ParkingSession.fromJson(
          response.data['session'] ?? response.data,
        );
        
        final index = _activeSessions.indexWhere((s) => s.id == sessionId);
        if (index != -1) {
          _activeSessions[index] = updatedSession;
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to request retrieval';
      notifyListeners();
      return false;
    }
  }

  /// Schedule vehicle retrieval
  Future<bool> scheduleRetrieval(String sessionId, DateTime scheduledTime) async {
    try {
      final response = await _apiService.post(
        ApiEndpoints.scheduleRetrieval(sessionId),
        data: {'scheduled_time': scheduledTime.toIso8601String()},
      );

      if (response.statusCode == 200) {
        final updatedSession = ParkingSession.fromJson(
          response.data['session'] ?? response.data,
        );
        
        final index = _activeSessions.indexWhere((s) => s.id == sessionId);
        if (index != -1) {
          _activeSessions[index] = updatedSession;
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to schedule retrieval';
      notifyListeners();
      return false;
    }
  }

  /// Complete parking session
  Future<bool> completeSession(String sessionId) async {
    try {
      final response = await _apiService.put(
        ApiEndpoints.sessionById(sessionId),
        data: {'status': 'completed'},
      );

      if (response.statusCode == 200) {
        _activeSessions.removeWhere((s) => s.id == sessionId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to complete session';
      notifyListeners();
      return false;
    }
  }

  /// Get session by ID
  ParkingSession? getSessionById(String sessionId) {
    try {
      return _activeSessions.firstWhere((s) => s.id == sessionId);
    } catch (e) {
      return null;
    }
  }

  void _setState(ParkingState newState) {
    _state = newState;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
