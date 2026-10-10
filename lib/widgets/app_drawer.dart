import 'package:flutter/material.dart';
import '../tracking.dart';
import '../developer.dart';
import '../l10n/app_localizations.dart';
import '../screens/auth_screen.dart';
import '../screens/contact_screen.dart';
import '../screens/credits_screen.dart';
import '../screens/developer_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/setup_screen.dart';
import '../session_manager.dart';
import '../user_session.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    void open(Widget page) {
      Navigator.pop(context); // Close drawer
      Navigator.push(context, MaterialPageRoute(builder: (context) => page));
    }

    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Image.asset('assets/logo.jpg', height: 48),
                const SizedBox(height: 12),
                Text(UserSession.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: nameTracking(UserSession.name, 2))),
                Text(t.drawerActive,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          ListTile(leading: const Icon(Icons.person_outline), title: Text(t.drawerProfile), onTap: () => open(const ProfileScreen())),
          ListTile(leading: const Icon(Icons.settings_outlined), title: Text(t.drawerPreferences), onTap: () => open(const SettingsScreen())),
          ListTile(leading: const Icon(Icons.checklist_rtl), title: Text(t.drawerSetup), onTap: () => open(const SetupScreen())),
          if (isDeveloper) ListTile(leading: const Icon(Icons.terminal), title: const Text('Developer tools'), onTap: () => open(const DeveloperScreen())),
          ListTile(leading: const Icon(Icons.sms_outlined), title: Text(t.drawerContact), onTap: () => open(const ContactScreen())),
          ListTile(leading: const Icon(Icons.info_outline), title: Text(t.drawerCredits), onTap: () => open(const CreditsScreen())),
          const Divider(color: Colors.grey, height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: Text(t.drawerSignOut, style: const TextStyle(color: Colors.redAccent)),
            onTap: () async {
              await SessionManager.clear();
              if (!context.mounted) return;
              // Replace the whole stack so Back can't return to a signed-in screen.
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const AuthScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
