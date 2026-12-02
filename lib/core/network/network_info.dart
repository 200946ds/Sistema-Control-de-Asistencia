import 'package:connectivity_plus/connectivity_plus.dart';

/// Contrato para consultar el estado de conectividad de red (Offline-First).
abstract class NetworkInfo {
  Future<bool> get isConnected;
  Stream<bool> get onConnectivityChanged;

  /// Permite activar o desactivar un modo offline simulado para pruebas en campo.
  bool get isSimulatedOffline;
  void setSimulatedOffline(bool value);
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity;
  bool _simulatedOffline = false;

  NetworkInfoImpl(this._connectivity);

  @override
  bool get isSimulatedOffline => _simulatedOffline;

  @override
  void setSimulatedOffline(bool value) {
    _simulatedOffline = value;
  }

  @override
  Future<bool> get isConnected async {
    if (_simulatedOffline) return false;
    final results = await _connectivity.checkConnectivity();
    return _hasActiveConnection(results);
  }

  @override
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map((results) {
      if (_simulatedOffline) return false;
      return _hasActiveConnection(results);
    });
  }

  bool _hasActiveConnection(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}
