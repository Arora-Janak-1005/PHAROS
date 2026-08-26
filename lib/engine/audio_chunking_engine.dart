import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';

enum EngineState { sleeping, active, processing }

class AudioChunkingEngine {
  static final AudioChunkingEngine _instance = AudioChunkingEngine._internal();
  factory AudioChunkingEngine() => _instance;
  AudioChunkingEngine._internal();

  final _audioRecorder = AudioRecorder();
  
  StreamSubscription<RecordState>? _recordSub;
  StreamSubscription<Amplitude>? _amplitudeSub;
  
  final _stateController = StreamController<EngineState>.broadcast();
  final _logController = StreamController<String>.broadcast();
  final _amplitudeController = StreamController<double>.broadcast();

  Stream<EngineState> get stateStream => _stateController.stream;
  Stream<String> get logStream => _logController.stream;
  Stream<double> get amplitudeStream => _amplitudeController.stream;

  bool _isRunning = false;
  
  Timer? _silenceTimer;
  Timer? _maxDurationTimer;
  final Duration _maxChunkDuration = const Duration(seconds: 10);
  int _chunkCounter = 0;
  String? _currentFilePath;

  Future<void> startEngine() async {
    if (_isRunning) return;
    
    _isRunning = true;
    _updateState(EngineState.active);
    
    final sysMic = await Permission.microphone.isGranted;
    final pluginMic = await _audioRecorder.hasPermission();
    _log('[MIC] Audio buffer starting. (SysGranted: $sysMic, PluginGranted: $pluginMic)');
    
    try {
      await _startRecordingChunk();
    } catch (e) {
      _isRunning = false;
      _updateState(EngineState.sleeping);
      _log('[ERR] Failed to start mic: $e');
    }
  }

  Future<void> stopEngine() async {
    if (!_isRunning) return;
    _isRunning = false;
    _silenceTimer?.cancel();
    _updateState(EngineState.processing);
    _log('[TEL] Call ended. Stopping engine...');
    
    await _stopAndSaveChunk();
    
    _updateState(EngineState.sleeping);
    _log('[ENGINE] Engine sleeping.');
  }

  Future<void> _startRecordingChunk() async {
    if (!_isRunning) return;

    Directory dir = await getApplicationDocumentsDirectory();
    final pharosDir = Directory('${dir.path}/Pharos');
    if (!await pharosDir.exists()) {
      await pharosDir.create(recursive: true);
    }
    
    _chunkCounter++;
    final fileName = 'pharos_chunk_${_chunkCounter.toString().padLeft(3, '0')}.wav';
    _currentFilePath = '${pharosDir.path}/$fileName';

    final config = const RecordConfig(
      encoder: AudioEncoder.wav,
      sampleRate: 16000,
      bitRate: 256000,
      numChannels: 1, // Mono
      androidConfig: AndroidRecordConfig(
        audioSource: AndroidAudioSource.voiceCommunication,
        audioManagerMode: AudioManagerMode.modeInCommunication,
      ),
    );

    await _audioRecorder.start(config, path: _currentFilePath!);
    
    _maxDurationTimer?.cancel();
    _maxDurationTimer = Timer(_maxChunkDuration, () {
      _log('[VAD] Max duration reached. Packaging chunk...');
      _cycleChunk();
    });
    
    _amplitudeSub?.cancel();
    _amplitudeSub = _audioRecorder.onAmplitudeChanged(const Duration(milliseconds: 100)).listen((amplitude) {
      _amplitudeController.add(amplitude.current);
      _handleAmplitude(amplitude.current);
    });
  }

  void _handleAmplitude(double currentDb) {
    // -45 dB is a rough threshold for silence, depending on the mic.
    if (currentDb < -45.0) {
      if (_silenceTimer == null || !_silenceTimer!.isActive) {
        _silenceTimer = Timer(const Duration(milliseconds: 800), () {
          _log('[VAD] Silence detected. Packaging chunk...');
          _cycleChunk();
        });
      }
    } else {
      _silenceTimer?.cancel();
    }
  }

  Future<void> _cycleChunk() async {
    _silenceTimer?.cancel();
    _updateState(EngineState.processing);
    await _stopAndSaveChunk();
    
    if (_isRunning) {
      _updateState(EngineState.active);
      await _startRecordingChunk();
    }
  }

  Future<void> _stopAndSaveChunk() async {
    _maxDurationTimer?.cancel();
    _amplitudeSub?.cancel();
    final path = await _audioRecorder.stop();
    if (path != null) {
      final file = File(path);
      if (await file.exists()) {
        final size = await file.length();
        final sizeKb = (size / 1024).toStringAsFixed(1);
        _log('[I/O] Chunk saved: ${path.split('/').last} (${sizeKb}kb)');
      }
    }
  }

  void _updateState(EngineState state) {
    _stateController.add(state);
  }

  void _log(String message) {
    _logController.add(message);
  }
  
  void dispose() {
    _recordSub?.cancel();
    _amplitudeSub?.cancel();
    _audioRecorder.dispose();
    _stateController.close();
    _logController.close();
    _amplitudeController.close();
  }
}
