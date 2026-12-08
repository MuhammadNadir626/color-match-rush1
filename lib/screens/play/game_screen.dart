
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../theme/app_colors.dart';
import '../../services/storage_service.dart';

class GameScreen extends StatefulWidget {
  final String mode;

  const GameScreen({
    super.key,
    this.mode = 'CLASSIC RUSH',
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random random = Random();

  static const String _gamesKey =
      'color_match_rush_games_played';

  final List<Map<String, dynamic>> allColors = [
    {'name': 'CYAN', 'color': AppColors.cyan},
    {'name': 'PINK', 'color': AppColors.pink},
    {'name': 'YELLOW', 'color': AppColors.yellow},
    {'name': 'PURPLE', 'color': AppColors.purple},
    {'name': 'RED', 'color': Colors.redAccent},
    {'name': 'GREEN', 'color': Colors.greenAccent},
    {'name': 'ORANGE', 'color': Colors.orange},
    {'name': 'BLUE', 'color': Colors.blueAccent},
  ];

  late Map<String, dynamic> targetColor;
  late List<Map<String, dynamic>> options;

  Timer? gameTimer;

  int score = 0;
  int lives = 3;
  int secondsLeft = 30;
  int bestScore = 0;

  bool gameOver = false;
  bool finishingGame = false;
  bool newPersonalBest = false;
  bool challengeCompleted = false;

  String feedbackMessage = 'READY? LET\'S PLAY!';
  Color feedbackColor = AppColors.cyan;

  bool get isEndless => widget.mode == 'ENDLESS';

  bool get isChallenge => widget.mode == 'CHALLENGE';

  int get startingTime {
    switch (widget.mode) {
      case 'TIME ATTACK':
        return 60;
      case 'CHALLENGE':
        return 45;
      case 'ENDLESS':
        return 0;
      default:
        return 30;
    }
  }

  int get startingLives {
    return isChallenge ? 2 : 3;
  }

  int get challengeTarget => 1500;

  @override
  void initState() {
    super.initState();

    lives = startingLives;
    secondsLeft = startingTime;

    _loadBestScore();
    _newRound();

    if (!isEndless) {
      _startTimer();
    }
  }

  Future<void> _loadBestScore() async {
    final savedBest = widget.mode == 'CLASSIC RUSH'
        ? await StorageService.getBestScore()
        : await StorageService.getModeBestScore(widget.mode);

    if (!mounted) return;

    setState(() {
      bestScore = savedBest;
    });
  }

  void _startTimer() {
    gameTimer?.cancel();

    if (isEndless) return;

    gameTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted || gameOver || finishingGame) {
          timer.cancel();
          return;
        }

        if (secondsLeft <= 1) {
          setState(() {
            secondsLeft = 0;
          });

          _finishGame();
        } else {
          setState(() {
            secondsLeft--;
          });
        }
      },
    );
  }

  void _newRound() {
    targetColor = allColors[random.nextInt(allColors.length)];

    final otherColors = allColors
        .where((item) => item['name'] != targetColor['name'])
        .toList();

    otherColors.shuffle(random);

    options = [
      targetColor,
      ...otherColors.take(3),
    ];

    options.shuffle(random);
  }

  void _selectColor(Map<String, dynamic> selected) {
    if (gameOver || finishingGame) return;

    final isCorrect = selected['name'] == targetColor['name'];

    if (isCorrect) {
      setState(() {
        score += 100;

        feedbackMessage = '+100 POINTS! CORRECT!';
        feedbackColor = AppColors.cyan;

        _newRound();
      });

      if (isChallenge && score >= challengeTarget) {
        challengeCompleted = true;
        _finishGame();
      }
    } else {
      setState(() {
        lives--;

        feedbackMessage = 'WRONG COLOR! TRY AGAIN';
        feedbackColor = AppColors.pink;

        if (lives <= 0) {
          lives = 0;
        }
      });

      if (lives <= 0) {
        _finishGame();
      }
    }
  }

  // Increment Games Played exactly once for this finished game.
  Future<void> _saveGamePlayedCount() async {
    final prefs = await SharedPreferences.getInstance();

    final currentGames = prefs.getInt(_gamesKey) ?? 0;

    await prefs.setInt(_gamesKey, currentGames + 1);
  }

  Future<void> _finishGame() async {
    if (!mounted || gameOver || finishingGame) return;

    // This guard prevents duplicate counting when multiple
    // finish conditions happen close together.
    finishingGame = true;
    gameTimer?.cancel();

    // Save completed game count persistently.
    await _saveGamePlayedCount();

    bool recordBroken;

    if (widget.mode == 'CLASSIC RUSH') {
      recordBroken = await StorageService.saveBestScore(score);
    } else {
      recordBroken = await StorageService.saveModeBestScore(
        widget.mode,
        score,
      );
    }

    final savedBest = widget.mode == 'CLASSIC RUSH'
        ? await StorageService.getBestScore()
        : await StorageService.getModeBestScore(widget.mode);

    if (!mounted) return;

    setState(() {
      gameOver = true;
      bestScore = savedBest;
      newPersonalBest = recordBroken;
    });
  }

  void _restartGame() {
    gameTimer?.cancel();

    setState(() {
      score = 0;
      lives = startingLives;
      secondsLeft = startingTime;

      gameOver = false;
      finishingGame = false;
      newPersonalBest = false;
      challengeCompleted = false;

      feedbackMessage = 'READY? LET\'S PLAY!';
      feedbackColor = AppColors.cyan;

      _newRound();
    });

    if (!isEndless) {
      _startTimer();
    }
  }

  String get timeLabel {
    return isEndless ? '∞' : '${secondsLeft}s';
  }

  String get livesLabel {
    return '$lives';
  }

  String get modeSubtitle {
    switch (widget.mode) {
      case 'TIME ATTACK':
        return '60 SECONDS • BEAT THE CLOCK';
      case 'ENDLESS':
        return 'NO TIMER • KEEP MATCHING';
      case 'CHALLENGE':
        return 'REACH 1500 POINTS TO WIN';
      default:
        return 'MATCH THE COLOR BEFORE TIME RUNS OUT';
    }
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (gameOver) {
      return Material(
        color: AppColors.background,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: _gameOverView(),
          ),
        ),
      );
    }

    return Material(
      color: AppColors.background,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Text(
                widget.mode,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.cyan,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                modeSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 22),

              Row(
                children: [
                  Expanded(
                    child: _statusCard(
                      'SCORE',
                      '$score',
                      AppColors.cyan,
                      Icons.stars_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statusCard(
                      'TIME',
                      timeLabel,
                      AppColors.yellow,
                      Icons.timer_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statusCard(
                      'LIVES',
                      livesLabel,
                      AppColors.pink,
                      Icons.favorite_rounded,
                    ),
                  ),
                ],
              ),

              if (!isEndless) ...[
                const SizedBox(height: 15),

                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: secondsLeft / startingTime,
                    minHeight: 7,
                    backgroundColor: AppColors.panel,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      secondsLeft <= 10
                          ? AppColors.pink
                          : AppColors.cyan,
                    ),
                  ),
                ),
              ],

              if (isChallenge) ...[
                const SizedBox(height: 16),
                _challengeProgress(),
              ],

              const SizedBox(height: 30),

              const Text(
                'FIND THIS COLOR',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 18),

              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 30,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: AppColors.panel,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: (targetColor['color'] as Color)
                        .withValues(alpha: 0.6),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (targetColor['color'] as Color)
                          .withValues(alpha: 0.08),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        key: ValueKey(targetColor['name']),
                        width: 115,
                        height: 115,
                        decoration: BoxDecoration(
                          color: targetColor['color'] as Color,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: (targetColor['color'] as Color)
                                  .withValues(alpha: 0.45),
                              blurRadius: 25,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        targetColor['name'] as String,
                        key: ValueKey(targetColor['name']),
                        style: TextStyle(
                          color: targetColor['color'] as Color,
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  feedbackMessage,
                  key: ValueKey(feedbackMessage),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: feedbackColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'SELECT THE MATCHING COLOR',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: options.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.65,
                ),
                itemBuilder: (context, index) {
                  final option = options[index];
                  final color = option['color'] as Color;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: color.withValues(alpha: 0.7),
                        width: 2,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _selectColor(option),
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.25),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 22),

              if (isChallenge)
                const Text(
                  'REACH 1500 POINTS TO COMPLETE',
                  style: TextStyle(
                    color: AppColors.yellow,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                )
              else
                const Text(
                  'CORRECT ANSWER = +100 POINTS',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),

              const SizedBox(height: 10),

              Text(
                isEndless
                    ? '3 LIVES • NO TIME LIMIT'
                    : isChallenge
                        ? '2 LIVES • 45 SECONDS'
                        : widget.mode == 'TIME ATTACK'
                            ? '3 LIVES • 60 SECONDS'
                            : '3 LIVES • 30 SECONDS',
                style: const TextStyle(
                  color: AppColors.pink,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _challengeProgress() {
    final progress = (score / challengeTarget).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.yellow.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'CHALLENGE TARGET',
                  style: TextStyle(
                    color: AppColors.yellow,
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                  ),
                ),
              ),
              Text(
                '$score / $challengeTarget',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.background,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.yellow,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),

          const SizedBox(height: 7),

          Text(
            title,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              value,
              key: ValueKey(value),
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gameOverView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: AppColors.panel,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: (challengeCompleted
                      ? AppColors.yellow
                      : AppColors.pink)
                  .withValues(alpha: 0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.pink.withValues(alpha: 0.08),
                blurRadius: 25,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                challengeCompleted
                    ? Icons.workspace_premium_rounded
                    : Icons.emoji_events_rounded,
                color: AppColors.yellow,
                size: 65,
              ),

              const SizedBox(height: 18),

              Text(
                challengeCompleted ? 'CHALLENGE WON!' : 'GAME OVER!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: challengeCompleted
                      ? AppColors.yellow
                      : AppColors.pink,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                widget.mode,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),

              if (newPersonalBest) ...[
                const SizedBox(height: 12),
                const Text(
                  'NEW PERSONAL BEST!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.yellow,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ],

              const SizedBox(height: 20),

              const Text(
                'YOUR FINAL SCORE',
                style: TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '$score PTS',
                style: const TextStyle(
                  color: AppColors.cyan,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: AppColors.yellow.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'PERSONAL BEST',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      '$bestScore PTS',
                      style: const TextStyle(
                        color: AppColors.yellow,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _restartGame,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text(
                    'PLAY AGAIN',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cyan,
                    foregroundColor: AppColors.background,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'BACK TO MODES',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
