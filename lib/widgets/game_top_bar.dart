
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_colors.dart';
import '../services/storage_service.dart';

class GameTopBar extends StatefulWidget {
  final VoidCallback onProfileTap;

  const GameTopBar({
    super.key,
    required this.onProfileTap,
  });

  @override
  State<GameTopBar> createState() => _GameTopBarState();
}

class _GameTopBarState extends State<GameTopBar> {
  static const String _coinsKey = 'color_match_rush_neon_coins';

  int coins = 0;
  int bestScore = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTopBarData();
  }

  Future<void> _loadTopBarData() async {
    final prefs = await SharedPreferences.getInstance();
    final score = await StorageService.getBestScore();

    if (!mounted) return;

    setState(() {
      coins = prefs.getInt(_coinsKey) ?? 0;
      bestScore = score;
      isLoading = false;
    });
  }

  int get playerLevel => 1 + (bestScore ~/ 500);

  String _formatCoins(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  Future<void> _showWallet() async {
    await _loadTopBarData();

    if (!mounted) return;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.panel,
          title: const Text(
            'NEON COIN WALLET',
            style: TextStyle(
              color: AppColors.yellow,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: AppColors.yellow,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                '${_formatCoins(coins)} Coins',
                style: const TextStyle(
                  color: AppColors.yellow,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Collect daily rewards from the Neon Chest.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'CLOSE',
                style: TextStyle(color: AppColors.cyan),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showNotifications() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.panel,
          title: const Row(
            children: [
              Icon(
                Icons.notifications_active_rounded,
                color: AppColors.yellow,
              ),
              SizedBox(width: 10),
              Text(
                'GAME UPDATES',
                style: TextStyle(
                  color: AppColors.cyan,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daily Neon Chest',
                style: TextStyle(
                  color: AppColors.yellow,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Visit Home every day to collect your coin reward.',
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 16),
              Text(
                'Game Modes',
                style: TextStyle(
                  color: AppColors.cyan,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Play Classic Rush, Time Attack, Endless and Challenge to improve your score.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'CLOSE',
                style: TextStyle(color: AppColors.cyan),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: _showWallet,
            borderRadius: BorderRadius.circular(20),
            child: _currencyChip(
              Icons.monetization_on_rounded,
              isLoading ? '...' : _formatCoins(coins),
              AppColors.yellow,
            ),
          ),

          const Spacer(),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: AppColors.pink.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.pink.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              isLoading ? 'LVL ...' : 'LVL $playerLevel',
              style: const TextStyle(
                color: AppColors.pink,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),

          const SizedBox(width: 8),

          _roundIcon(
            Icons.notifications_none_rounded,
            _showNotifications,
          ),

          const SizedBox(width: 6),

          _roundIcon(
            Icons.person_outline_rounded,
            widget.onProfileTap,
          ),
        ],
      ),
    );
  }

  Widget _currencyChip(
    IconData icon,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 5),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundIcon(
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.05),
            border: Border.all(
              color: AppColors.cyan.withValues(alpha: 0.4),
            ),
          ),
          child: Icon(
            icon,
            color: AppColors.cyan,
            size: 18,
          ),
        ),
      ),
    );
  }
}
