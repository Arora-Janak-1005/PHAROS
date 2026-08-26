import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:notification_listener_service/notification_listener_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  bool micGranted = false;
  bool phoneGranted = false;
  bool notificationGranted = false;
  bool notificationAccessGranted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    final mic = await Permission.microphone.isGranted;
    final phone = await Permission.phone.isGranted;
    final notif = await Permission.notification.isGranted;
    final notifAccess = await NotificationListenerService.isPermissionGranted();
    
    if (mounted) {
      setState(() {
        micGranted = mic;
        phoneGranted = phone;
        notificationGranted = notif;
        notificationAccessGranted = notifAccess;
      });
    }
  }

  void _openSettings() {
    openAppSettings();
  }
  
  void _requestNotificationAccess() async {
    await NotificationListenerService.requestPermission();
    _checkPermissions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('PREFERENCES', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Color(0xFF0F172A))),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'App Permissions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
          ),
          const Text(
            'Toggle to open system settings to modify permissions.',
            style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 24),
          _buildPermissionTile('Microphone', Icons.mic, micGranted, _openSettings),
          _buildPermissionTile('Phone / Calls', Icons.phone, phoneGranted, _openSettings),
          _buildPermissionTile('Notifications', Icons.notifications, notificationGranted, _openSettings),
          _buildPermissionTile('Notification Access (VoIP)', Icons.message, notificationAccessGranted, _requestNotificationAccess),
        ],
      ),
    );
  }

  Widget _buildPermissionTile(String title, IconData icon, bool isGranted, VoidCallback onToggle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isGranted ? const Color(0xFF2563EB).withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: isGranted ? const Color(0xFF2563EB) : Colors.grey),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        subtitle: Text(
          isGranted ? 'Enabled' : 'Disabled', 
          style: TextStyle(color: isGranted ? Colors.green.shade600 : Colors.red.shade400, fontWeight: FontWeight.w600)
        ),
        trailing: Switch(
          value: isGranted,
          onChanged: (val) => onToggle(),
          activeTrackColor: const Color(0xFF2563EB).withValues(alpha: 0.5),
          activeThumbColor: const Color(0xFF2563EB),
          inactiveThumbColor: Colors.grey.shade400,
          inactiveTrackColor: Colors.grey.shade200,
        ),
      ),
    );
  }
}
