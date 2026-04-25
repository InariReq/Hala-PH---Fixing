import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:halaph/services/auth_service.dart';
import 'package:halaph/services/notification_service.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({Key? key}) : super(key: key);

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AuthService();
  User? _user;
  bool _loading = false;
  bool _notificationsEnabled = false;
  TimeOfDay _notificationTime = TimeOfDay(hour: 9, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final u = await _auth.getCurrentUser();
    setState(() {
      _user = u;
    });
  }

  Future<void> _login() async {
    setState(() { _loading = true; });
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();
    final user = await _auth.login(email, pass);
    setState(() { _loading = false; _user = user; });
  }

  Future<void> _logout() async {
    await _auth.logout();
    setState(() { _user = null; });
  }

  Future<void> _toggleNotifications(bool value) async {
    setState(() { _notificationsEnabled = value; });
    if (value) {
      await NotificationService.initialize();
      final hour = _notificationTime.hour;
      final minute = _notificationTime.minute;
      await NotificationService.scheduleDailyNotification(
        hour: hour,
        minute: minute,
        title: 'Plan Reminder',
        body: 'Review your itinerary for today!',
      );
    }
  }

  @override
 Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: const Text('Accounts')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _user == null ? _buildLogin() : _buildAccountDetails(),
      ),
    ),
  );
 }

  Widget _buildLogin() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sign in to your account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        TextField(
          controller: _emailController,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        TextField(
          controller: _passwordController,
          decoration: const InputDecoration(labelText: 'Password'),
          obscureText: true,
        ),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: _loading ? null : _login, child: _loading ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : Text('Login'))
      ],
    );
  }

  Widget _buildAccountDetails() {
    final name = _user?.name ?? '';
    final email = _user?.email ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Welcome, $name', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        SizedBox(height: 8),
        Text('Email: $email'),
        SizedBox(height: 20),
        ElevatedButton(onPressed: _logout, child: Text('Logout')),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Reminders'),
            Switch(value: _notificationsEnabled, onChanged: _toggleNotifications),
          ],
        ),
        SizedBox(height: 8),
        Text('Time: ${_notificationTime.format(context)}'),
        ElevatedButton(
          onPressed: _notificationsEnabled ? () async {
            final picked = await showTimePicker(context: context, initialTime: _notificationTime);
            if (picked != null) {
              setState(() { _notificationTime = picked; });
              // Reschedule with new time
              await NotificationService.initialize();
              await NotificationService.scheduleDailyNotification(hour: picked.hour, minute: picked.minute, title: 'Plan Reminder', body: 'Review your itinerary for today!');
            }
          } : null,
          child: const Text('Set Reminder Time'),
        ),
      ],
    );
  }
}
