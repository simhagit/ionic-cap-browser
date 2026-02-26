import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Abstraction for checking network connectivity.
///
/// This allows the app to gracefully handle offline scenarios and makes
/// the dependency injectable / testable.
abstract class NetworkInfo {
  /// Returns `true` if the device currently has an active internet connection.
  Future<bool> get isConnected;

  /// A stream that emits `true` when the device gains connectivity and
  /// `false` when it loses connectivity.
  Stream<bool> get onConnectivityChanged;
}

/// Concrete implementation of [NetworkInfo] backed by the
/// [connectivity_plus](https://pub.dev/packages/connectivity_plus) package.
class NetworkInfoImpl implements NetworkInfo {
  NetworkInfoImpl({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> get isConnected async {
    final results = await _connectivity.checkConnectivity();
    return _hasConnection(results);
  }

  @override
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged
        .map((results) => _hasConnection(results));
  }

  /// Determines whether any of the reported [ConnectivityResult] values
  /// represent an active internet connection.
  ///
  /// [ConnectivityResult.none] indicates no connectivity. All other values
  /// (wifi, mobile, ethernet, vpn, bluetooth, other) are treated as
  /// connected.
  static bool _hasConnection(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((result) => result != ConnectivityResult.none);
  }
}
