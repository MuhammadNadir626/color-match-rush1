
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../theme/app_colors.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  static const String _coinsKey = 'color_match_rush_neon_coins';
  static const String _ownedKey = 'color_match_rush_shop_owned';
  static const String _themeKey = 'color_match_rush_equipped_theme';
  static const String _packKey = 'color_match_rush_equipped_pack';

  int coins = 0;
  bool isLoading = true;

  String equippedTheme = 'default';
  String equippedPack = 'default';

  List<String> ownedItems = ['default'];

  final List<Map<String, dynamic>> themes = [
    {
      'id': 'cyber_blue',
      'name': 'Cyber Blue',
      'price': 100,
      'description': 'Electric blue neon style',
      'color': const Color(0xFF20DDF5),
      'secondary': const Color(0xFF087CA8),
      'icon': Icons.bolt_rounded,
    },
    {
      'id': 'purple_galaxy',
      'name': 'Purple Galaxy',
      'price': 150,
      'description': 'Mystical purple atmosphere',
      'color': const Color(0xFF9B62FF),
      'secondary': const Color(0xFF512DA8),
      'icon': Icons.auto_awesome_rounded,
    },
    {
      'id': 'pink_storm',
      'name': 'Pink Storm',
      'price': 200,
      'description': 'Powerful pink neon look',
      'color': const Color(0xFFFF3F91),
      'secondary': const Color(0xFFAD1457),
      'icon': Icons.favorite_rounded,
    },
  ];

  final List<Map<String, dynamic>> colorPacks = [
    {
      'id': 'toxic_green',
      'name': 'Toxic Green',
      'price': 100,
      'description': 'Fresh green color collection',
      'color': const Color(0xFF39FF75),
      'secondary': const Color(0xFF008F45),
      'icon': Icons.eco_rounded,
    },
    {
      'id': 'sunset_fire',
      'name': 'Sunset Fire',
      'price': 175,
      'description': 'Hot orange and red colors',
      'color': const Color(0xFFFF8A32),
      'secondary': const Color(0xFFE53935),
      'icon': Icons.local_fire_department_rounded,
    },
    {
      'id': 'ice_crystal',
      'name': 'Ice Crystal',
      'price': 250,
      'description': 'Cool icy blue collection',
      'color': const Color(0xFF80DEFF),
      'secondary': const Color(0xFF2979FF),
      'icon': Icons.ac_unit_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadShopData();
  }

  Future<void> _loadShopData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedCoins = prefs.getInt(_coinsKey) ?? 0;
    final savedOwned = prefs.getStringList(_ownedKey) ?? ['default'];

    if (!mounted) return;

    setState(() {
      coins = savedCoins;
      ownedItems = savedOwned;
      equippedTheme = prefs.getString(_themeKey) ?? 'default';
      equippedPack = prefs.getString(_packKey) ?? 'default';
      isLoading = false;
    });
  }

  Future<void> _buyItem(Map<String, dynamic> item, String type) async {
    final id = item['id'] as String;
    final price = item['price'] as int;

    if (ownedItems.contains(id)) {
      _showMessage('You already own this item!');
      return;
    }

    if (coins < price) {
      _showMessage('Not enough Neon Coins! Open your daily chest.');
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    final currentCoins = prefs.getInt(_coinsKey) ?? 0;

    if (currentCoins < price) {
      await _loadShopData();
      if (mounted) {
        _showMessage('Not enough Neon Coins!');
      }
      return;
    }

    final newCoins = currentCoins - price;
    final updatedOwned = [
      ...ownedItems,
      id,
    ];

    await prefs.setInt(_coinsKey, newCoins);
    await prefs.setStringList(_ownedKey, updatedOwned);

    if (!mounted) return;

    setState(() {
      coins = newCoins;
      ownedItems = updatedOwned;
    });

    _showMessage('${item['name']} unlocked successfully!');

    await _equipItem(item, type);
  }

  Future<void> _equipItem(
    Map<String, dynamic> item,
    String type,
  ) async {
    final id = item['id'] as String;

    if (!ownedItems.contains(id)) return;

    final prefs = await SharedPreferences.getInstance();

    if (type == 'theme') {
      await prefs.setString(_themeKey, id);
    } else {
      await prefs.setString(_packKey, id);
    }

    if (!mounted) return;

    setState(() {
      if (type == 'theme') {
        equippedTheme = id;
      } else {
        equippedPack = id;
      }
    });

    _showMessage('${item['name']} equipped!');
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.panel,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Widget _buildWallet() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF34255E),
            Color(0xFF142D52),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.yellow.withValues(alpha: 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.12),
            blurRadius: 18,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.yellow.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.monetization_on_rounded,
              color: AppColors.yellow,
              size: 34,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR COIN BALANCE',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$coins NEON COINS',
                  style: const TextStyle(
                    color: AppColors.yellow,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.account_balance_wallet_rounded,
            color: AppColors.yellow,
            size: 26,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 23,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShopItem(
    Map<String, dynamic> item,
    String type,
  ) {
    final id = item['id'] as String;
    final name = item['name'] as String;
    final price = item['price'] as int;
    final color = item['color'] as Color;
    final secondary = item['secondary'] as Color;
    final icon = item['icon'] as IconData;

    final isOwned = ownedItems.contains(id);
    final isEquipped = type == 'theme'
        ? equippedTheme == id
        : equippedPack == id;

    final canAfford = coins >= price;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: color.withValues(alpha: 0.38),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 85,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.30),
                  secondary.withValues(alpha: 0.30),
                  AppColors.background,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: color.withValues(alpha: 0.35),
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: 43,
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: color,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['description'] as String,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: AppColors.yellow,
                    size: 17,
                  ),
                  Text(
                    '$price',
                    style: const TextStyle(
                      color: AppColors.yellow,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isEquipped
                  ? null
                  : isOwned
                      ? () => _equipItem(item, type)
                      : () => _buyItem(item, type),
              style: ElevatedButton.styleFrom(
                backgroundColor: isEquipped
                    ? AppColors.muted.withValues(alpha: 0.18)
                    : isOwned
                        ? color
                        : canAfford
                            ? color
                            : AppColors.muted.withValues(alpha: 0.20),
                foregroundColor: isOwned && !isEquipped
                    ? AppColors.background
                    : isEquipped
                        ? AppColors.muted
                        : AppColors.background,
                disabledBackgroundColor:
                    AppColors.muted.withValues(alpha: 0.12),
                disabledForegroundColor: AppColors.muted,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                isEquipped
                    ? 'EQUIPPED'
                    : isOwned
                        ? 'EQUIP'
                        : canAfford
                            ? 'BUY NOW'
                            : 'NOT ENOUGH COINS',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.cyan,
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.cyan,
      backgroundColor: AppColors.panel,
      onRefresh: _loadShopData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SHOP HEADER

            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NEON SHOP',
                        style: TextStyle(
                          color: AppColors.cyan,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Unlock your ultimate gaming style!',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.shopping_bag_rounded,
                  color: AppColors.pink,
                  size: 32,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // WALLET

            _buildWallet(),

            const SizedBox(height: 25),

            // THEMES

            _buildSectionTitle(
              'NEON THEMES',
              'Change your gaming style',
              Icons.palette_rounded,
              AppColors.cyan,
            ),

            const SizedBox(height: 14),

            ...themes.map(
              (item) => _buildShopItem(item, 'theme'),
            ),

            const SizedBox(height: 18),

            // COLOR PACKS

            _buildSectionTitle(
              'COLOR PACKS',
              'Unlock fresh color collections',
              Icons.color_lens_rounded,
              AppColors.pink,
            ),

            const SizedBox(height: 14),

            ...colorPacks.map(
              (item) => _buildShopItem(item, 'pack'),
            ),

            const SizedBox(height: 18),

            Center(
              child: Text(
                '${ownedItems.length - 1} ITEMS UNLOCKED',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
