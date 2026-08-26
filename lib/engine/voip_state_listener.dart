import 'dart:async';
import 'package:notification_listener_service/notification_listener_service.dart';
import 'package:notification_listener_service/notification_event.dart';

class VoipStateListener {
  static final VoipStateListener _instance = VoipStateListener._internal();
  factory VoipStateListener() => _instance;
  VoipStateListener._internal();

  final _stateController = StreamController<bool>.broadcast();
  Stream<bool> get stateStream => _stateController.stream;

  StreamSubscription<ServiceNotificationEvent>? _subscription;
  bool _isVoipActive = false;

  void startListening(Function(bool) onStateChanged) {
    _subscription = NotificationListenerService.notificationsStream.listen((event) {
      // We look for typical VoIP app package names
      final pkg = event.packageName.toLowerCase();
      
      // Known VoIP packages
      final isVoipPackage = pkg.contains('whatsapp') || 
                            pkg.contains('messenger') || 
                            pkg.contains('telegram') ||
                            pkg.contains('meet') ||
                            pkg.contains('skype') ||
                            pkg.contains('discord') ||
                            pkg.contains('viber');

      // Typical keywords in ongoing call notifications
      final title = event.title.toLowerCase();
      final content = event.content.toLowerCase();
      
      final isCallActive = title.contains('call') || content.contains('call') ||
                           title.contains('ongoing') || content.contains('ongoing');

      // Detect if it was removed
      final isRemoved = event.hasRemoved;

      if (isVoipPackage && isCallActive) {
        if (!isRemoved && !_isVoipActive) {
          _isVoipActive = true;
          _stateController.add(true);
          onStateChanged(true);
        } else if (isRemoved && _isVoipActive) {
          _isVoipActive = false;
          _stateController.add(false);
          onStateChanged(false);
        }
      }
    });
  }

  void stopListening() {
    _subscription?.cancel();
  }
}
