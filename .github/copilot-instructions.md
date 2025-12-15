## Copilot instructions for aavak_egs

Purpose
- Help AI coding agents be productive in this repository by documenting the project's architecture, conventions, and important touchpoints.

Big picture (how the app is organized)
- Flutter app using GetX for navigation/state (`lib/main.dart`, `lib/utils/router_utils.dart`).
- Modules live under `lib/modules/*` (screens + controllers). Use `Get.lazyPut` bindings when adding controllers.
- Services are singletons under `lib/services/` (examples: `DeepLinkService`, `FirebaseService`, `App1ApiService`, `AuthService`). Prefer `.instance` or factory constructors for shared services.
- Local storage uses `lib/services/storage_service/` (Hive + secure storage wrappers). `AuthService` persists tokens and flags via `Storage.instance`.

Key flows and integration points
- App initialization: `AppUtils.initDependency()` (calls Firebase init and storage) — see `lib/utils/app_utils.dart`.
- Routing: `RouterUtils.pages` defines GetX routes and bindings. Add pages here and use `RouterUtils.<route>` keys.
- Deep links: `DeepLinkService` centralizes all deep-link handling; SplashScreen waits for initial deep-link processing before navigating (`lib/services/deep_link_service.dart`, `lib/modules/splash/splash_screen.dart`).
- Auth & tokens: `AuthService` manages `access_token`, `refresh_token`, `hash_token`, and a `pending_login_request` flag for cross-app flow.
- API client: `App1ApiService` wraps HTTP calls, handles token refresh and logging. Base URL comes from `lib/api/api_const.dart`.
- Firebase & notifications: `FirebaseService` initializes Firebase with `lib/firebase_options.dart` and configures FCM + local notifications; background handler is `_firebaseMessagingBackgroundHandler`.

Project-specific conventions
- Naming: services end with `Service` and expose a singleton via `.instance` or factory. Controllers end with `Controller` and are injected via `Get.lazyPut`.
- Navigation: always use `RouterUtils` for route names; use `Get.offAllNamed` for full-app navigation from Splash/DeepLink flows.
- Deep-link deduping: `DeepLinkService` guards against duplicate links using `_lastHandledUri` and a short time window — preserve that pattern if extending.
- Storage keys: string keys (e.g. `_accessTokenKey`) live inside `AuthService` — prefer these when reading/writing tokens.

Build / run / debug
- Run (release with env file):
  - `flutter run --release --dart-define-from-file=.env`
- Build apk (split per abi):
  - `flutter build apk --release --split-per-abi --dart-define-from-file=.env`
- Tests: repository uses default Flutter test harness under `test/`.

Quick examples (what to change and where)
- Add a new screen + controller:
  - Create `lib/modules/<feature>/<feature>_screen.dart` and `<feature>_controller.dart`.
  - Register route in `lib/utils/router_utils.dart` and add a `GetPage` with `binding: BindingsBuilder(() => Get.lazyPut(() => <Feature>Controller()))`.
- Add an API call that requires auth:
  - Use `App1ApiService` for requests. On 401/403, `App1ApiService` attempts `refreshTokenIfNeeded()` and retries.
- Hook into deep-link flow:
  - Update `DeepLinkService._processDeepLinkParams` to handle new params and use provided callbacks (`onNavigateToLogin`, `onNavigateToHome`) for UI actions.

Files to inspect for details
- [lib/main.dart](lib/main.dart)
- [lib/utils/app_utils.dart](lib/utils/app_utils.dart)
- [lib/utils/router_utils.dart](lib/utils/router_utils.dart)
- [lib/services/deep_link_service.dart](lib/services/deep_link_service.dart)
- [lib/services/firebase_service/firebase_service.dart](lib/services/firebase_service/firebase_service.dart)
- [lib/services/app1_api_service.dart](lib/services/app1_api_service.dart)
- [lib/services/auth_service.dart](lib/services/auth_service.dart)

How AI agents should behave here
- Prefer minimal, focused changes: update the specific route/binding/service rather than refactoring large swaths.
- Preserve singleton patterns and storage keys; do not change token-storage semantics without explicit tests.
- When adding navigation, use `RouterUtils` route constants to avoid mismatches.
- For deep-link changes, keep the deduping and processing flags intact; SplashScreen relies on `isProcessingDeepLink`.

If anything is unclear
- Ask for the intended user flow (e.g., where should a deep-link navigate?). Provide code references and propose a small patch.

---
Please review and tell me any missing details or conventions to include.
