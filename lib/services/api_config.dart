class ApiConfig {
  ApiConfig._();

  // Local Laravel backend. The phone and development PC must share the same Wi-Fi.
  // Change this to the public HTTPS API URL when deploying the backend.
  static const String baseUrl = 'http://192.168.0.136/api';
}
