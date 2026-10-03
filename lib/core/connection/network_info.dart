import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl(this.connectivity);

  @override
  Future<bool> get isConnected async {
    final List<ConnectivityResult> connectivityResults =
        await connectivity.checkConnectivity();

    // إذا كانت القائمة تحتوي على none فهعني أنه لا يوجد اتصال
    if (connectivityResults.contains(ConnectivityResult.none)) {
      return false;
    }
    return true;
  }
}
