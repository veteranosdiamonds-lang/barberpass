import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@pragma('vm:entry-point')
Future<void> styloFirebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class StyloPushNotifications {
  StyloPushNotifications._();

  static final StyloPushNotifications instance = StyloPushNotifications._();

  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();
  bool _initialized = false;
  String? _lastToken;
  String? _lastUserId;

  Future<void> initialize() async {
    if (_initialized || defaultTargetPlatform != TargetPlatform.android) return;

    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(styloFirebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;
      await messaging.setAutoInitEnabled(true);
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      _foregroundSubscription = FirebaseMessaging.onMessage.listen((message) {
        final title = message.notification?.title ?? message.data['title']?.toString() ?? 'Stylo';
        final body = message.notification?.body ?? message.data['body']?.toString() ?? '';
        messengerKey.currentState?.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
            backgroundColor: const Color(0xFF332A20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xFFFFF8EB), fontWeight: FontWeight.w900)),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(body, style: const TextStyle(color: Color(0xFFE7D8BE))),
                ],
              ],
            ),
          ),
        );
      });

      _tokenSubscription = messaging.onTokenRefresh.listen((token) {
        unawaited(_saveToken(token));
      });

      _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((state) {
        if (state.event == AuthChangeEvent.signedOut) {
          unawaited(_removeCurrentToken());
        } else if (state.session?.user != null) {
          unawaited(_registerCurrentToken());
        }
      });

      if (Supabase.instance.client.auth.currentUser != null) {
        await _registerCurrentToken();
      }

      _initialized = true;
    } catch (error, stackTrace) {
      debugPrint('Stylo push notifications could not initialize: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _registerCurrentToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null && token.isNotEmpty) {
      await _saveToken(token);
    }
  }

  Future<void> _saveToken(String token) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      if (_lastToken != null && _lastToken != token && _lastUserId == user.id) {
        await Supabase.instance.client
            .from('push_tokens')
            .delete()
            .eq('token', _lastToken!)
            .eq('user_id', user.id);
      }

      await Supabase.instance.client.from('push_tokens').upsert(
        {
          'user_id': user.id,
          'token': token,
          'platform': 'android',
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
        onConflict: 'token',
      );
      _lastToken = token;
      _lastUserId = user.id;
    } catch (error, stackTrace) {
      debugPrint('Stylo push token registration failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> unregisterCurrentDevice() async {
    await _removeCurrentToken();
  }

  Future<void> _removeCurrentToken() async {
    try {
      final token = _lastToken;
      final userId = _lastUserId;
      if (token == null || userId == null) return;

      await Supabase.instance.client
          .from('push_tokens')
          .delete()
          .eq('token', token)
          .eq('user_id', userId);
      _lastToken = null;
      _lastUserId = null;
    } catch (error, stackTrace) {
      debugPrint('Stylo push token cleanup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> dispose() async {
    await _authSubscription?.cancel();
    await _tokenSubscription?.cancel();
    await _foregroundSubscription?.cancel();
    _authSubscription = null;
    _tokenSubscription = null;
    _foregroundSubscription = null;
    _initialized = false;
  }
}
