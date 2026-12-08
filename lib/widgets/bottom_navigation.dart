
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class GameBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const GameBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  static const icons = [
    Icons.home_rounded,
    Icons.sports_esports_rounded,
    Icons.grid_view_rounded,
    Icons.emoji_events_rounded,
    Icons.person_rounded,
  ];

  static const labels = [
    'Home',
    'Play',
    'Modes',
    'Rank',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.10),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 65,
          child: Row(
            children: List.generate(icons.length, (index) {
              final isSelected = selectedIndex == index;
              final color = isSelected
                  ? AppColors.cyan
                  : AppColors.muted;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.cyan.withValues(alpha: 0.07)
                          : Colors.transparent,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icons[index],
                          color: color,
                          size: 22,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          labels[index],
                          style: TextStyle(
                            color: color,
                            fontSize: 9,
                            fontWeight: isSelected
                                ? FontWeight.w900
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
