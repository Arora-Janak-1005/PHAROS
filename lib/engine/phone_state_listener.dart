import 'dart:async';
import 'package:phone_state/phone_state.dart';

enum CallState { idle, ringing, inCall }

class PhoneStateListener {
  static final PhoneStateListener _instance = PhoneStateListener._internal();
  factory PhoneStateListener() => _instance;
  PhoneStateListener._internal();

  final _stateController = StreamController<CallState>.broadcast();
  Stream<CallState> get stateStream => _stateController.stream;

  StreamSubscription<PhoneState>? _subscription;
  CallState _currentState = CallState.idle;

  void startListening(Function(CallState) onStateChanged) {
    _subscription = PhoneState.stream.listen((event) {
      CallState newState = CallState.idle;
      
      switch (event.status) {
        case PhoneStateStatus.CALL_INCOMING:
          newState = CallState.ringing;
          break;
        case PhoneStateStatus.CALL_STARTED:
          newState = CallState.inCall;
          break;
        case PhoneStateStatus.CALL_ENDED:
        case PhoneStateStatus.NOTHING:
        default:
          newState = CallState.idle;
          break;
      }

      if (newState != _currentState) {
        _currentState = newState;
        _stateController.add(newState);
        onStateChanged(newState);
      }
    });
  }

  void stopListening() {
    _subscription?.cancel();
  }
}
