import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../style.dart';

class MessMenuScreen extends StatefulWidget {
  const MessMenuScreen({super.key});

  @override
  State<MessMenuScreen> createState() => _MessMenuScreenState();
}

class _MessMenuScreenState extends State<MessMenuScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Day → {Breakfast: [...], Lunch: [...], Dinner: [...]}
  final Map<String, Map<String, List<String>>> _weeklyMenu = {
    'Mon': {},
    'Tue': {},
    'Wed': {},
    'Thu': {},
    'Fri': {},
    'Sat': {},
    'Sun': {},
  };

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    _loadMenusFromFirestore();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMenusFromFirestore() async {
    final db = FirebaseFirestore.instance;

    try {
      for (final day in _weeklyMenu.keys) {
        final doc = await db.collection('messMenu').doc(day).get();
        if (!doc.exists) continue;

        final data = doc.data()!;
        _weeklyMenu[day] = {
          'Breakfast': (data['breakfast'] as String? ?? '')
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList(),
          'Lunch': (data['lunch'] as String? ?? '')
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList(),
          'Dinner': (data['dinner'] as String? ?? '')
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList(),
        };
      }

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Failed to load mess menu: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mess Menu'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primaryRed,
          labelColor: AppColors.primaryRed,
          unselectedLabelColor: AppColors.secondaryGrey,
          labelStyle: AppTextStyles.bodyMedium(context).copyWith(
            fontWeight: FontWeight.w600,
          ),
          tabs: _weeklyMenu.keys.map((day) => Tab(text: day)).toList(),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            _error!,
            style: AppTextStyles.bodyMedium(context),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: _weeklyMenu.entries.map((entry) {
        final dayMenu = entry.value;
        if (dayMenu.isEmpty) {
          return Center(
            child: Text(
              'No menu set for this day yet.',
              style: AppTextStyles.bodyMedium(context),
            ),
          );
        }
        return _buildDayMenu(dayMenu);
      }).toList(),
    );
  }

  Widget _buildDayMenu(Map<String, List<String>> dayMenu) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildMealCard(
          'Breakfast',
          dayMenu['Breakfast'] ?? const [],
          Icons.wb_sunny,
          const Color(0xFFFBD38D),
        ),
        const SizedBox(height: 16),
        _buildMealCard(
          'Lunch',
          dayMenu['Lunch'] ?? const [],
          Icons.lunch_dining,
          const Color(0xFF68D391),
        ),
        const SizedBox(height: 16),
        _buildMealCard(
          'Dinner',
          dayMenu['Dinner'] ?? const [],
          Icons.dinner_dining,
          const Color(0xFF9F7AEA),
        ),
      ],
    );
  }

  Widget _buildMealCard(
      String mealType, List<String> items, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: AppDecorations.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 12),
              Text(
                mealType,
                style: AppTextStyles.heading3(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Text(
              'No items added.',
              style: AppTextStyles.bodyMedium(context),
            )
          else
            ...items.map(
                  (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: color,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      item,
                      style: AppTextStyles.bodyMedium(context),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
