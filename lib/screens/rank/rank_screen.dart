
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../services/storage_service.dart';

class RankScreen extends StatefulWidget {
  const RankScreen({super.key});

  @override
  State<RankScreen> createState() => _RankScreenState();
}

class _RankScreenState extends State<RankScreen> {
  int bestScore = 0;
  bool isLoading = true;

  final List<Map<String, dynamic>> demoPlayers = [
    {
      'name': 'ColorKing',
      'score': 9850,
      'color': AppColors.yellow,
    },
    {
      'name': 'NeonMaster',
      'score': 8920,
      'color': AppColors.cyan,
    },
    {
      'name': 'RushPro',
      'score': 7640,
      'color': AppColors.pink,
    },
    {
      'name': 'FastFinger',
      'score': 6780,
      'color': AppColors.purple,
    },
    {
      'name': 'PixelHero',
      'score': 5950,
      'color': AppColors.cyan,
    },
    {
      'name': 'ColorStar',
      'score': 5420,
      'color': AppColors.pink,
    },
    {
      'name': 'GameLegend',
      'score': 4890,
      'color': AppColors.purple,
    },
    {
      'name': 'SpeedyX',
      'score': 4250,
      'color': AppColors.yellow,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadBestScore();
  }

  Future<void> _loadBestScore() async {
    final score = await StorageService.getBestScore();

    if (!mounted) return;

    setState(() {
      bestScore = score;
      isLoading = false;
    });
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

  List<Map<String, dynamic>> get leaderboard {
    final players = demoPlayers
        .map((player) => Map<String, dynamic>.from(player))
        .toList();

    players.add({
      'name': 'YOU',
      'score': bestScore,
      'color': AppColors.cyan,
      'isUser': true,
    });

    players.sort(
      (a, b) => (b['score'] as int).compareTo(a['score'] as int),
    );

    return players;
  }

  int get currentRank {
    return leaderboard.indexWhere(
          (player) => player['isUser'] == true,
        ) +
        1;
  }

  @override
  Widget build(BuildContext context) {
    final players = leaderboard;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Column(
              children: [
                Text(
                  'LEADERBOARD',
                  style: TextStyle(
                    color: AppColors.cyan,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'TOP COLOR CHAMPIONS',
                  style: TextStyle(
                    color: AppColors.yellow,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // CURRENT RANK

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.panel,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.cyan.withValues(alpha: 0.4),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cyan.withValues(alpha: 0.08),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.yellow,
                  size: 55,
                ),

                const SizedBox(height: 10),

                const Text(
                  'YOUR CURRENT RANK',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                if (isLoading)
                  const CircularProgressIndicator(
                    color: AppColors.cyan,
                  )
                else
                  Text(
                    '#$currentRank',
                    style: const TextStyle(
                      color: AppColors.cyan,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                const SizedBox(height: 8),

                Text(
                  '${_formatScore(bestScore)} PTS',
                  style: const TextStyle(
                    color: AppColors.yellow,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'LOCAL RANK • DEMO LEADERBOARD',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'TOP PLAYERS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: CircularProgressIndicator(
                  color: AppColors.cyan,
                ),
              ),
            )
          else
            ...List.generate(
              players.length,
              (index) {
                final player = players[index];

                final name = player['name'] as String;
                final score = player['score'] as int;
                final color = player['color'] as Color;
                final isUser = player['isUser'] == true;

                return _rankRow(
                  index + 1,
                  name,
                  score,
                  color,
                  isUser,
                );
              },
            ),

          const SizedBox(height: 15),

          Center(
            child: TextButton.icon(
              onPressed: _loadBestScore,
              icon: const Icon(
                Icons.refresh_rounded,
                color: AppColors.cyan,
              ),
              label: const Text(
                'REFRESH RANK',
                style: TextStyle(
                  color: AppColors.cyan,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rankRow(
    int rank,
    String name,
    int score,
    Color color,
    bool isUser,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: isUser
            ? AppColors.cyan.withValues(alpha: 0.12)
            : AppColors.panel,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isUser
              ? AppColors.cyan
              : color.withValues(alpha: 0.3),
          width: isUser ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '#$rank',
              style: TextStyle(
                color: rank == 1 ? AppColors.yellow : color,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),

          const SizedBox(width: 10),

          CircleAvatar(
            radius: 19,
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(
              isUser
                  ? Icons.person_rounded
                  : Icons.sports_esports_rounded,
              color: color,
              size: 22,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              isUser ? '$name (YOU)' : name,
              style: TextStyle(
                color: isUser ? AppColors.cyan : Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Text(
            '${_formatScore(score)} PTS',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
