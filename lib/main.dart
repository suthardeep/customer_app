import 'package:aavak_egs/modules/splash/splash_controller.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:aavak_egs/theme/app_theme.dart';
import 'package:aavak_egs/theme/theme_controller.dart';
import 'package:aavak_egs/utils/app_route_observer.dart';
import 'package:aavak_egs/utils/app_utils.dart';
import 'package:aavak_egs/utils/dilaog_utils.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/modules/splash/splash_screen.dart';
import 'package:toastification/toastification.dart';
import 'package:aavak_egs/services/connectivity_service.dart';
import 'package:aavak_egs/modules/no_connection/no_connection_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await AppUtils.initDependency();

    // Initialize connectivity service early so UI can react to offline state
    await Get.putAsync<ConnectivityService>(
      () async => await ConnectivityService().init(),
    );

    // Don't initialize deep links here - let SplashScreen handle it
    WidgetsFlutterBinding.ensureInitialized().addPostFrameCallback((_) async {
      await AppTrackingTransparency.requestTrackingAuthorization();
    });
  } catch (e) {
    // Log error but don't crash the app
    print('Warning: Error during app initialization: $e');
    print('App will continue with limited functionality');
  }

  try {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  } catch (e) {
    print('Warning: Error setting system UI: $e');
  }

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      final ThemeController themeController = Get.put(ThemeController());
      return ToastificationWrapper(
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1)),
          child: GetMaterialApp(
            title: 'Aavak EGS',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeController.themeMode,
            navigatorKey: DialogUtils.navigatorKey,
            initialRoute: RouterUtils.initialRouter,
            defaultTransition: Transition.native,
            transitionDuration: const Duration(milliseconds: 200),
            getPages: RouterUtils.pages,
            unknownRoute: GetPage(
              name: RouterUtils.splash,
              page: () => const SplashScreen(),
              binding: BindingsBuilder(() => Get.lazyPut(() => SplashController())),
            ),
            enableLog: false,
            logWriterCallback: null,
            scrollBehavior: const ScrollBehavior().copyWith(
              physics: const BouncingScrollPhysics(),
            ),
            navigatorObservers: [AppRouteObserver()],
            builder: (context, child) {
              // Add error boundary for better crash handling and show no-connection overlay
              if (child == null) {
                return const SizedBox.shrink();
              }

              final conn = Get.find<ConnectivityService>();
              return Obx(() {
                final base = MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(1));
                return Stack(
                  children: [
                    MediaQuery(data: base, child: child),
                    if (!conn.isConnected.value)
                      Positioned.fill(
                        child: NoConnectionScreen(
                          onRetry: () async {
                            await conn.checkNow();
                          },
                        ),
                      ),
                  ],
                );
              });
            },
          ),
        ),
      );
    } catch (e) {
      print('Error building MyApp: $e');
      // Return a simple error widget if there's a critical error
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('App Error: $e'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Try to restart the app
                    runApp(MyApp());
                  },
                  child: const Text('Restart App'),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }
}
