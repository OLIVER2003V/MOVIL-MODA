/// Configuración centralizada de la API
class ApiConfig {
  /// URL base de la API
  /// Cambiar esta URL para apuntar a diferentes entornos:
  /// - Emulador Android: http://10.0.2.2:3000/api
  /// - Emulador iOS: http://localhost:3000/api
  /// - Dispositivo físico: http://<IP_LOCAL>:3000/api
  /// - Producción: https://tu-dominio.com/api
  static const String baseUrl = 'https://llx02x66-3000.brs.devtunnels.ms/api';
  // static const String baseUrl = 'http://10.0.2.2:3000/api';
}
