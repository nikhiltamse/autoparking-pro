/// API endpoint paths
class ApiEndpoints {
  // Authentication
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String googleAuth = '/api/auth/google';
  static const String logout = '/api/auth/logout';
  static const String me = '/api/auth/me';
  static const String refreshToken = '/api/auth/refresh';
  
  // Vehicles
  static const String vehicles = '/api/users/vehicles';
  static String vehicleById(String id) => '/api/users/vehicles/$id';
  
  // Parking Sessions
  static const String parkingSessions = '/api/parking/sessions';
  static String sessionById(String id) => '/api/parking/sessions/$id';
  static String retrieveSession(String id) => '/api/parking/sessions/$id/retrieve';
  static String scheduleRetrieval(String id) => '/api/parking/sessions/$id/schedule';
  
  // Parking Availability
  static const String parkingAvailability = '/api/parking/availability';
  static const String parkingSlots = '/api/parking/slots';
  
  // Guest Parking
  static const String guestRequests = '/api/parking/guest-requests';
  static String guestRequestById(String id) => '/api/parking/guest-requests/$id';
  
  // Authorized Users
  static const String authorizedUsers = '/api/users/authorized';
  static String authorizedUserById(String id) => '/api/users/authorized/$id';
  
  // Notifications
  static const String registerDevice = '/api/notifications/register';
  static const String unregisterDevice = '/api/notifications/unregister';
}
