import 'package:flutter/material.dart';
import 'package:aavak_egs/utils/logs_utils.dart';

class AppRouteObserver extends RouteObserver<ModalRoute<dynamic>> {
  static List<String> routerNames = [];

  static bool containsRoute(String routeName) {
    return routerNames.any((route) => route == routeName);
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    if (route.settings.name != null) {
      routerNames.add(route.settings.name ?? "");
    }
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    if (route.settings.name != null) {
      routerNames.remove(route.settings.name ?? "");
    }
    super.didPop(route, previousRoute);
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    if (route.settings.name != null) {
      routerNames.remove(route.settings.name ?? "");
    }
    super.didRemove(route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    try {
      final index = routerNames.indexOf(oldRoute!.settings.name!);
      if (index != -1) {
        routerNames[index] = newRoute!.settings.name!;
      } else {
        routerNames.remove(newRoute!.settings.name!);
      }
    } catch (e) {
      LogsUtils.error("Error on didReplace => ${e.toString()}", name: "AppRouteObserver");
    }
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}

