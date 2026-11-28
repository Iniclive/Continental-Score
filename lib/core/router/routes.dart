/// Rutas de la app (DT 7.1). Los widgets navegan con estas constantes,
/// nunca con cadenas sueltas (DT 7.2).
abstract final class Routes {
  static const home = '/';

  /// Crear partida (`SetupFlowScreen`).
  static const create = '/create';

  /// Unirse a una partida por QR o código (`JoinScreen`).
  static const join = '/join';
}
