/// Configuración centralizada de la API
class ApiConfig {
  /// URL base de la API
  /// Cambiá la IP por la de tu PC en la red local (ipconfig → IPv4)
  /// - Emulador Android : http://10.0.2.2:3000/api
  /// - Dispositivo físico: http://<IP_LOCAL>:3000/api   ← estás aquí
  /// - Producción       : https://tu-dominio.com/api
  // Para consumir el microservicio de IA -> https://swproyect-sentiment-moda-api.hf.space/analizar-perfil
  //static const String baseUrl = 'http://192.168.0.16:3000/api';
  static const String baseUrl = 'https://backend-moda.onrender.com/api';
}
