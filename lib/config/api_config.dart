/// API Configuration for Upscalor AI
class ApiConfig {
  // Image Upscaling API Configuration (https://image-upscaling.net)
  static const String baseUrl = 'https://image-upscaling.net';
  static const String clientId = '257bd8cba0686e20f0afff34d8edf78b';
  
  // Endpoints
  static const String uploadEndpoint = '/upscaling_upload';
  static const String statusEndpoint = '/upscaling_get_status';
  static const String accountEndpoint = '/account';
  
  // Timeouts
  static const Duration uploadTimeout = Duration(minutes: 2);
  static const Duration downloadTimeout = Duration(minutes: 2);
  static const Duration statusCheckTimeout = Duration(seconds: 30);
  
  // Retry and polling configuration
  static const int maxRetries = 3;
  static const int maxStatusCheckAttempts = 60; // 2 minutes with 2s delay
  static const int statusCheckDelaySeconds = 2;
}
