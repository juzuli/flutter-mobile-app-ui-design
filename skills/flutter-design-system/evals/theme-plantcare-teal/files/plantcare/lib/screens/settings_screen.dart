import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _darkMode = false;
  bool _rainSkip = false;

  void _saved() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Success!'),
        content: const Text('Settings saved successfully! 🎉'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: ListView(
        padding: const EdgeInsets.only(top: 60, left: 20, right: 20),
        children: [
          const Text('Settings ⚙️', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Customize your experience', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          const SizedBox(height: 24),
          _SettingCard(
            icon: Icons.notifications,
            color: Colors.orange,
            title: 'Notifications',
            trailing: Switch(
              value: _notifications,
              activeColor: const Color(0xFF7C3AED),
              onChanged: (v) {
                setState(() => _notifications = v);
                _saved();
              },
            ),
          ),
          _SettingCard(
            icon: Icons.dark_mode,
            color: Colors.indigo,
            title: 'Dark Mode',
            trailing: Switch(
              value: _darkMode,
              activeColor: const Color(0xFF7C3AED),
              onChanged: (v) => setState(() => _darkMode = v),
            ),
          ),
          _SettingCard(
            icon: Icons.umbrella,
            color: Colors.blue,
            title: 'Skip watering when it rains',
            trailing: Switch(
              value: _rainSkip,
              activeColor: const Color(0xFF7C3AED),
              onChanged: (v) => setState(() => _rainSkip = v),
            ),
          ),
          _SettingCard(icon: Icons.straighten, color: Colors.teal, title: 'Units', subtitle: 'Metric'),
          _SettingCard(icon: Icons.access_time, color: Colors.pink, title: 'Reminder time', subtitle: '8:00 AM'),
          _SettingCard(icon: Icons.help, color: Colors.green, title: 'Help & Support'),
          _SettingCard(icon: Icons.star, color: Colors.amber, title: 'Rate us ⭐'),
          _SettingCard(icon: Icons.delete, color: Colors.red, title: 'Delete all data', onTap: () {}),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () {},
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)]),
                borderRadius: BorderRadius.circular(30),
              ),
              alignment: Alignment.center,
              child: const Text('Log Out', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 16),
          Center(child: Text('Version 1.0.0', style: TextStyle(color: Colors.grey[500]))),
        ],
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingCard({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                if (subtitle != null)
                  Text(subtitle!, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
            const Spacer(),
            if (trailing != null) trailing!,
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
