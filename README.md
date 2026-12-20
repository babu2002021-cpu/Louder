# Louder (Flutter)

Voice + video calling app with a user side and a host side. Runs with mock data out of the box.

## Run
1. Install Flutter (3.22+).
2. In this folder run `flutter create . --platforms=android,ios` once. It adds the android/ and ios/ folders and keeps lib/ and pubspec.yaml.
3. `flutter pub get`
4. `flutter run`

## Folder map
- lib/main.dart, router.dart, theme.dart: app shell, routes, colors
- lib/state.dart: Riverpod providers
- lib/services/api.dart: REST client (mock on). Set `useMock = false` when backend is ready
- lib/services/call_service.dart: LiveKit wiring (commented, enable with a server token)
- lib/screens/: splash, login, user_home, wallet, host_home, call_screen

## Turn the demo into the real thing
1. Backend per louder-backend-design.md (auth, wallet, calls, payouts).
2. Replace demo coin changes with server responses and WebSocket `balance.updated`.
3. Enable LiveKit in call_service.dart using the token from `POST /calls/{id}/accept`.
4. Add Firebase push plus CallKit (iOS) and ConnectionService (Android) for ringing when the app is closed.
5. Add Razorpay checkout in wallet_screen.dart. Only the server webhook credits coins.
6. Android permissions: RECORD_AUDIO, CAMERA, INTERNET, POST_NOTIFICATIONS. iOS: NSMicrophoneUsageDescription, NSCameraUsageDescription.
