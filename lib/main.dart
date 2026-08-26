import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:permission_handler/permission_handler.dart';

import 'engine/audio_chunking_engine.dart';
import 'engine/phone_state_listener.dart';
import 'engine/voip_state_listener.dart';
import 'screens/auth_screen.dart';
import 'screens/main_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'session_manager.dart';
import 'widgets/app_drawer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await requestPermissions();
  await initializeService();
  
  final service = FlutterBackgroundService();
  if (!await service.isRunning()) {
    await service.startService();
  }
  
  runApp(const PharosApp());
}

Future<void> requestPermissions() async {
  await [
    Permission.microphone,
    Permission.phone,
    Permission.notification,
  ].request();
}

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false,
      isForegroundMode: true,
      initialNotificationTitle: 'PHAROS Background Engine',
      initialNotificationContent: 'Initializing...',
      foregroundServiceNotificationId: 888,
      foregroundServiceTypes: [AndroidForegroundType.microphone],
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onStart,
      onBackground: onIosBackground,
    ),
  );
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });
    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });
    service.on('stopService').listen((event) {
      service.stopSelf();
    });

    service.setForegroundNotificationInfo(
      title: "PHAROS: Actively monitoring call audio",
      content: "Waiting for call state changes...",
    );
  }

  final audioEngine = AudioChunkingEngine();
  final phoneStateListener = PhoneStateListener();
  final voipStateListener = VoipStateListener();

  audioEngine.logStream.listen((log) {
    service.invoke('log', {'message': log});
  });

  audioEngine.stateStream.listen((state) {
    service.invoke('engine_state', {'state': state.index});
  });
  
  audioEngine.amplitudeStream.listen((amp) {
    service.invoke('amplitude', {'value': amp});
  });

  bool isCellularActive = false;
  bool isVoipActive = false;

  void evaluateEngineState() {
    final shouldBeActive = isCellularActive || isVoipActive;
    if (shouldBeActive) {
      service.invoke('log', {'message': '[ENG] Call detected (Cellular: $isCellularActive, VoIP: $isVoipActive). Starting engine...'});
      audioEngine.startEngine();
    } else {
      service.invoke('log', {'message': '[ENG] All calls ended. Stopping engine...'});
      audioEngine.stopEngine();
    }
  }

  phoneStateListener.startListening((state) {
    service.invoke('phone_state', {'state': state.index});
    
    if (service is AndroidServiceInstance) {
       service.setForegroundNotificationInfo(
        title: "PHAROS",
        content: state == CallState.inCall ? "Actively monitoring call audio" : "Waiting for call...",
      );
    }
    
    isCellularActive = (state == CallState.inCall);
    evaluateEngineState();
  });

  voipStateListener.startListening((isActive) {
    service.invoke('log', {'message': '[VOIP] Status changed: $isActive'});
    
    if (service is AndroidServiceInstance) {
       service.setForegroundNotificationInfo(
        title: "PHAROS",
        content: isActive ? "Actively monitoring VoIP audio" : "Waiting for call...",
      );
    }
    
    isVoipActive = isActive;
    evaluateEngineState();
  });

  service.on('forceStart').listen((event) {
    service.invoke('log', {'message': '[USER] Manual override: Start'});
    audioEngine.startEngine();
  });

  service.on('forceStop').listen((event) {
    service.invoke('log', {'message': '[USER] Manual override: Stop'});
    audioEngine.stopEngine();
  });
}

class PharosApp extends StatefulWidget {
  const PharosApp({super.key});

  @override
  State<PharosApp> createState() => _PharosAppState();
}

class _PharosAppState extends State<PharosApp> with WidgetsBindingObserver {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || 
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      SessionManager.saveExitTime();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PHAROS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), // Clean, light background
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF003399), // Deep Pharos Blue
          secondary: Color(0xFF2563EB), // Bright Blue
          surface: Colors.white,
          onSurface: Color(0xFF1E293B),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Color(0xFF334155)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF0F172A)),
          titleTextStyle: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      home: FutureBuilder<bool>(
        future: SessionManager.isSessionValid(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final isValid = snapshot.data ?? false;
          return isValid ? const MainScreen() : const AuthScreen();
        },
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<String> logs = ['[SYS] PHAROS initialized.'];
  EngineState engineState = EngineState.sleeping;
  CallState callState = CallState.idle;
  double currentAmplitude = -100.0;
  List<double> amplitudeHistory = List.filled(40, -100.0, growable: true);
  
  final ScrollController _scrollController = ScrollController();
  final service = FlutterBackgroundService();

  @override
  void initState() {
    super.initState();
    _setupServiceListeners();
  }

  void _setupServiceListeners() {
    service.on('log').listen((event) {
      if (event != null && event['message'] != null) {
        setState(() {
          logs.add(event['message']);
        });
        _scrollToBottom();
      }
    });

    service.on('engine_state').listen((event) {
      if (event != null && event['state'] != null) {
        setState(() {
          engineState = EngineState.values[event['state']];
        });
      }
    });
    
    service.on('phone_state').listen((event) {
      if (event != null && event['state'] != null) {
        setState(() {
          callState = CallState.values[event['state']];
        });
      }
    });

    service.on('amplitude').listen((event) {
      if (event != null && event['value'] != null) {
        setState(() {
          currentAmplitude = event['value'];
          amplitudeHistory.add(currentAmplitude);
          if (amplitudeHistory.length > 40) {
            amplitudeHistory.removeAt(0);
          }
        });
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PHAROS'),
        centerTitle: true,
      ),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildStatusDashboard(),
            const SizedBox(height: 24),
            _buildAnalyticsWidgets(),
            const SizedBox(height: 24),
            _buildWaveformGraph(),
            const SizedBox(height: 24),
            Expanded(child: _buildTerminal()),
            const SizedBox(height: 16),
            _buildManualOverride(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDashboard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatusItem('Phone State', callState.name.toUpperCase(), _getCallStateColor()),
          _buildStatusItem('Engine State', engineState.name.toUpperCase(), _getEngineStateColor()),
        ],
      ),
    );
  }

  Color _getCallStateColor() {
    switch (callState) {
      case CallState.idle: return Colors.grey;
      case CallState.ringing: return Colors.orange;
      case CallState.inCall: return Colors.redAccent;
    }
  }

  Color _getEngineStateColor() {
    switch (engineState) {
      case EngineState.sleeping: return Colors.grey;
      case EngineState.active: return Theme.of(context).colorScheme.primary;
      case EngineState.processing: return Theme.of(context).colorScheme.secondary;
    }
  }

  Widget _buildStatusItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color),
          ),
          child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildAnalyticsWidgets() {
    // Simulate analytical data based on amplitude for UI demonstration
    int pitch = engineState == EngineState.active ? (120 + (currentAmplitude + 50) * 2).clamp(85, 255).toInt() : 0;
    String freq = engineState == EngineState.active ? "${(pitch * 2.5).clamp(300, 3400).toInt()} Hz" : "--";

    return Row(
      children: [
        Expanded(
          child: _buildMetricCard('EST. PITCH', pitch > 0 ? '$pitch Hz' : '--', Icons.graphic_eq),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard('FREQUENCY', freq, Icons.waves),
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary, // Deep blue background
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.cyanAccent, size: 28),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 1.5)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildWaveformGraph() {
    return Container(
      height: 80,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: amplitudeHistory.map((amp) {
          // Focus the visual range on realistic voice levels to amplify UI movement
          double minDb = -50.0;
          double normalized = ((amp - minDb) / (0 - minDb)).clamp(0.0, 1.0);
          double height = 4.0 + (normalized * 60.0);
          
          return AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 4,
            height: height,
            decoration: BoxDecoration(
              color: engineState == EngineState.active 
                  ? Theme.of(context).colorScheme.secondary 
                  : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTerminal() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ListView.builder(
        controller: _scrollController,
        itemCount: logs.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0),
            child: Text(
              logs[index],
              style: TextStyle(
                color: logs[index].contains('[ERR]') ? Colors.redAccent : const Color(0xFF475569),
                fontSize: 13,
                fontFamily: 'monospace',
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildManualOverride() {
    final isActive = engineState != EngineState.sleeping;
    return ElevatedButton(
      onPressed: () {
        if (isActive) {
          service.invoke('forceStop');
        } else {
          service.invoke('forceStart');
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? Colors.red.shade50 : Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
        foregroundColor: isActive ? Colors.red : Theme.of(context).colorScheme.secondary,
        side: BorderSide(color: isActive ? Colors.red.shade200 : Theme.of(context).colorScheme.secondary.withValues(alpha: 0.3)),
        elevation: 0,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(isActive ? 'FORCE STOP ENGINE' : 'FORCE START ENGINE', style: const TextStyle(letterSpacing: 1.5, fontWeight: FontWeight.bold)),
    );
  }
}
