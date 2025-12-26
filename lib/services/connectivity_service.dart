import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:flutter/widgets.dart';

class ConnectivityService extends GetxService with WidgetsBindingObserver {
  final RxBool isConnected = true.obs;

  StreamSubscription<ConnectivityResult>? _connectivitySub;
  StreamSubscription<InternetConnectionStatus>? _internetSub;

  Future<ConnectivityService> init() async {
    final has = await InternetConnectionChecker().hasConnection;
    isConnected.value = has;

    _connectivitySub = Connectivity().onConnectivityChanged.listen((_) async {
      final hasConnection = await InternetConnectionChecker().hasConnection;
      isConnected.value = hasConnection;
    });

    _internetSub = InternetConnectionChecker().onStatusChange.listen((status) {
      isConnected.value = status == InternetConnectionStatus.connected;
    });

    return this;
  }

  Future<void> checkNow() async {
    final has = await InternetConnectionChecker().hasConnection;
    isConnected.value = has;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        checkNow();
        break;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.paused:
        break;
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  void onClose() {
    _connectivitySub?.cancel();
    _internetSub?.cancel();
    super.onClose();
  }
}
