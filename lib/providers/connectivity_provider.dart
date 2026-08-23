import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:profile_explorer/core/network/network_info.dart';

class ConnectivityProvider extends ChangeNotifier {
  ConnectivityProvider(this._networkInfo) {
    _sub = _networkInfo.onConnectivityChanged.listen((online) {
      if (_online == online) {
        return;
      }
      _online = online;
      notifyListeners();
    });
  }

  final NetworkInfo _networkInfo;
  StreamSubscription<bool>? _sub;
  bool _online = true;

  bool get isOnline => _online;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
