
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../theme/app_colors.dart';
import '../../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String _soundKey =
      'color_match_rush_sound_enabled';

  static const String _notificationsKey =
      'color_match_rush_notifications_enabled';

  static const String _gamesKey =
      'color_match_rush_games_played';

  String playerName = 'COLOR CHAMPION';
  int bestScore = 0;
  int gamesPlayed = 0;

  bool soundEnabled = true;
  bool notificationsEnabled = true;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    final savedName = await StorageService.getProfileName();
    final score = await StorageService.getBestScore();

    if (!mounted) return;

    setState(() {
      playerName = savedName;
      soundEnabled = prefs.getBool(_soundKey) ?? true;
      notificationsEnabled =
          prefs.getBool(_notificationsKey) ?? true;
      gamesPlayed = prefs.getInt(_gamesKey) ?? 0;
      bestScore = score;
      isLoading = false;
    });
  }

  int get playerLevel {
    return 1 + (bestScore ~/ 500);
  }

  String _formatScore(int score) {
    final digits = score.toString();
    final result = StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        result.write(',');
      }

      result.write(digits[i]);
    }

    return result.toString();
  }

  Future<void> _editProfile() async {
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return _EditProfileDialog(
          initialName: playerName == 'COLOR CHAMPION'
              ? ''
              : playerName,
        );
      },
    );

    if (newName == null || newName.trim().isEmpty) {
      return;
    }

    final cleanName = newName.trim();

    await StorageService.saveProfileName(cleanName);

    if (!mounted) return;

    setState(() {
      playerName = cleanName;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Player name saved successfully!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _toggleSound() async {
    final newValue = !soundEnabled;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, newValue);

    if (!mounted) return;

    setState(() {
      soundEnabled = newValue;
    });
  }

  Future<void> _toggleNotifications() async {
    final newValue = !notificationsEnabled;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, newValue);

    if (!mounted) return;

    setState(() {
      notificationsEnabled = newValue;
    });
  }

  void _showAbout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.panel,
          title: const Text(
            'COLOR MATCH RUSH',
            style: TextStyle(
              color: AppColors.cyan,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: const Text(
            'Think Fast • Match Colors • Beat Record\n\n'
            'A neon color reflex game featuring '
            'Classic Rush, Time Attack, Endless '
            'and Challenge modes.',
            style: TextStyle(
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'CLOSE',
                style: TextStyle(
                  color: AppColors.cyan,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // LEGAL MENU
  void _showLegal() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.panel,
          title: const Text(
            'LEGAL',
            style: TextStyle(
              color: AppColors.cyan,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: const Text(
            'Please review the privacy information '
            'for COLOR MATCH RUSH.',
            style: TextStyle(
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'CLOSE',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _showPrivacyPolicy();
              },
              child: const Text(
                'PRIVACY POLICY',
                style: TextStyle(
                  color: AppColors.cyan,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  
  
  
  // PRIVACY POLICY
  void _showPrivacyPolicy() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.panel,
          title: const Text(
            'PRIVACY POLICY',
            style: TextStyle(
              color: AppColors.cyan,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: const Text(
                'COLOR MATCH RUSH\n'
                'Privacy Policy\n\n'
                'Effective Date: November 23, 2026\n\n'
                '1. Introduction\n'
                'COLOR MATCH RUSH is an offline color '
                'reflex and arcade game. This Privacy '
                'Policy explains how the game handles '
                'information when you use it.\n\n'
                '2. Information Stored on Your Device\n'
                'The game may store gameplay progress '
                'and preferences locally on your device, '
                'including:\n'
                '- Player name\n'
                '- Best score and games played\n'
                '- Coins or in-game coin balance\n'
                '- Daily reward progress or claim status\n'
                '- Sound and other game preferences\n\n'
                'This information helps the game '
                'remember your progress and settings '
                'between sessions.\n\n'
                '3. Personal Information\n'
                'COLOR MATCH RUSH does not require '
                'an account or ask you to provide '
                'personal information to play.\n\n'
                'Your player name is used to display '
                'your in-game profile. Please do not '
                'use sensitive personal information '
                'as your player name.\n\n'
                '4. Offline Use and Data Sharing\n'
                'The game supports offline gameplay. '
                'Information saved locally on your '
                'device, such as scores, coins, and '
                'daily reward progress, is not sent '
                'to the developer servers.\n\n'
                'The game does not include '
                'advertisements or use third-party '
                'analytics or online tracking services.\n\n'
                '5. Data Security\n'
                'Game information is stored on your '
                'device. Please keep your device '
                'protected, as the security of locally '
                'stored information also depends on '
                'your device and its settings.\n\n'
                '6. Deleting Your Information\n'
                'You can delete locally stored game '
                'information by clearing the application '
                'storage or uninstalling the game.\n\n'
                'This may permanently remove your '
                'saved scores, coins, daily reward '
                'progress, and preferences. Device '
                'backups may retain app data according '
                'to your device settings.\n\n'
                '7. Children Privacy\n'
                'The game does not knowingly collect '
                'children personal information through '
                'online services. It uses local device '
                'storage for gameplay progress and '
                'preferences.\n\n'
                '8. Changes to This Privacy Policy\n'
                'This Privacy Policy may be updated '
                'if the game or its privacy practices '
                'change. The latest version will be '
                'published on the official policy page.\n\n'
                '9. Contact Us\n'
                'Developer / Organization: '
                'IQBAL CONTRACTORS & DEVELOPERS\n'
                'Email: asaddev488@gmail.com\n\n'
                'If you have questions or concerns '
                'about this Privacy Policy, please '
                'contact us using the email address '
                'above.',
                style: TextStyle(
                  color: Colors.white70,
                  height: 1.5,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'CLOSE',
                style: TextStyle(
                  color: AppColors.cyan,
                ),
              ),
            ),
          ],
        );
      },
    );
  }




  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          const SizedBox(height: 10),

          // PROFILE HEADER
          Container(
            padding: const EdgeInsets.all(22),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.panel,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.cyan.withValues(alpha: 0.4),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cyan.withValues(alpha: 0.07),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: Color(0xFF20345A),
                  child: Icon(
                    Icons.person_rounded,
                    color: AppColors.cyan,
                    size: 48,
                  ),
                ),

                const SizedBox(height: 14),

                Text(
                  playerName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  isLoading
                      ? 'LOADING PROFILE...'
                      : 'LEVEL $playerLevel PLAYER',
                  style: const TextStyle(
                    color: AppColors.yellow,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 12),

                TextButton.icon(
                  onPressed: _editProfile,
                  icon: const Icon(
                    Icons.edit_rounded,
                    size: 16,
                  ),
                  label: const Text('EDIT NAME'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.cyan,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // PLAYER STATS
          Row(
            children: [
              Expanded(
                child: _statCard(
                  isLoading ? '...' : _formatScore(bestScore),
                  'BEST SCORE',
                  AppColors.cyan,
                  Icons.emoji_events,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _statCard(
                  isLoading ? '...' : gamesPlayed.toString(),
                  'GAMES PLAYED',
                  AppColors.pink,
                  Icons.sports_esports,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // PROFILE AND SETTINGS
          _settingTile(
            Icons.person_outline,
            'Edit Profile',
            AppColors.cyan,
            onTap: _editProfile,
          ),

          _settingTile(
            soundEnabled
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
            'Sound Settings',
            AppColors.purple,
            trailing: Switch(
              value: soundEnabled,
              activeThumbColor: AppColors.cyan,
              onChanged: (_) => _toggleSound(),
            ),
            onTap: _toggleSound,
          ),

          _settingTile(
            notificationsEnabled
                ? Icons.notifications_active_rounded
                : Icons.notifications_off_rounded,
            'Notifications',
            AppColors.yellow,
            trailing: Switch(
              value: notificationsEnabled,
              activeThumbColor: AppColors.yellow,
              onChanged: (_) => _toggleNotifications(),
            ),
            onTap: _toggleNotifications,
          ),

          _settingTile(
            Icons.info_outline_rounded,
            'About Game',
            AppColors.pink,
            onTap: _showAbout,
          ),

          // LEGAL AND PRIVACY POLICY
          _settingTile(
            Icons.gavel_rounded,
            'Legal',
            AppColors.cyan,
            onTap: _showLegal,
          ),

          const SizedBox(height: 15),

          const Text(
            'COLOR MATCH RUSH • NEON ARCADE',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String value,
    String label,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 20,
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 27,
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingTile(
    IconData icon,
    String title,
    Color color, {
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 24,
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                if (trailing != null)
                  trailing
                else
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: AppColors.muted,
                    size: 15,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Separate dialog widget: it owns and disposes its controller.
class _EditProfileDialog extends StatefulWidget {
  final String initialName;

  const _EditProfileDialog({
    required this.initialName,
  });

  @override
  State<_EditProfileDialog> createState() =>
      _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialName,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.panel,
      title: const Text(
        'EDIT PROFILE',
        style: TextStyle(
          color: AppColors.cyan,
          fontWeight: FontWeight.w900,
        ),
      ),
      content: TextField(
        controller: _controller,
        maxLength: 20,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        style: const TextStyle(
          color: Colors.white,
        ),
        decoration: InputDecoration(
          hintText: 'Enter player name',
          hintStyle: const TextStyle(
            color: AppColors.muted,
          ),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(
              color: AppColors.cyan,
            ),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(
              color: AppColors.pink,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text(
            'CANCEL',
            style: TextStyle(
              color: AppColors.muted,
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            final name = _controller.text.trim();

            if (name.isNotEmpty) {
              Navigator.of(context).pop(name);
            }
          },
          child: const Text(
            'SAVE',
            style: TextStyle(
              color: AppColors.cyan,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
