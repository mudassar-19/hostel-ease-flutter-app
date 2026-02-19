import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../style.dart';

class MessUpdatationScreen extends StatefulWidget {
  const MessUpdatationScreen({super.key});

  @override
  State<MessUpdatationScreen> createState() => _MessUpdatationScreenState();
}

class _MessUpdatationScreenState extends State<MessUpdatationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final Map<String, Map<String, TextEditingController>> _menuControllers = {
    'Mon': {
      'Breakfast':
      TextEditingController(text: 'Paratha, Omelet, Tea/Coffee'),
      'Lunch': TextEditingController(text: 'Chicken Curry, Rice, Salad'),
      'Dinner': TextEditingController(text: 'Dal Makhani, Roti, Vegetables'),
    },
    'Tue': {
      'Breakfast':
      TextEditingController(text: 'Halwa Puri, Chana, Tea/Coffee'),
      'Lunch': TextEditingController(text: 'Biryani, Raita, Salad'),
      'Dinner': TextEditingController(text: 'Chicken Karahi, Naan, Rice'),
    },
    'Wed': {
      'Breakfast': TextEditingController(
          text: 'Scrambled Eggs, Toast, Tea/Coffee'),
      'Lunch': TextEditingController(text: 'Beef Nihari, Naan, Salad'),
      'Dinner':
      TextEditingController(text: 'Veg Pulao, Raita, Chicken Tikka'),
    },
    'Thu': {
      'Breakfast':
      TextEditingController(text: 'Aloo Paratha, Yogurt, Tea/Coffee'),
      'Lunch': TextEditingController(text: 'Fish Curry, Rice, Dal, Salad'),
      'Dinner': TextEditingController(text: 'Palak Paneer, Roti, Rice'),
    },
    'Fri': {
      'Breakfast':
      TextEditingController(text: 'French Toast, Fruit, Tea/Coffee'),
      'Lunch':
      TextEditingController(text: 'Chicken Biryani, Raita, Salad'),
      'Dinner': TextEditingController(
          text: 'BBQ - Seekh Kebab, Naan, Chutney'),
    },
    'Sat': {
      'Breakfast': TextEditingController(text: 'Chanay, Puri, Tea/Coffee'),
      'Lunch':
      TextEditingController(text: 'Mutton Korma, Rice, Naan, Salad'),
      'Dinner': TextEditingController(
          text: 'Chinese Rice, Manchurian, Spring Rolls'),
    },
    'Sun': {
      'Breakfast':
      TextEditingController(text: 'Pancakes, Honey, Tea/Coffee'),
      'Lunch': TextEditingController(
          text: 'Chicken Tikka Masala, Naan, Rice, Salad'),
      'Dinner': TextEditingController(text: 'Dal Fry, Roti, Aloo Gobi'),
    },
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    _loadMenusFromFirestore();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _menuControllers.forEach((day, meals) {
      meals.forEach((meal, controller) {
        controller.dispose();
      });
    });
    super.dispose();
  }

  Future<void> _loadMenusFromFirestore() async {
    final db = FirebaseFirestore.instance;

    try {
      for (final day in _menuControllers.keys) {
        final doc = await db.collection('messMenu').doc(day).get();
        if (!doc.exists) continue;

        final data = doc.data()!;
        _menuControllers[day]!['Breakfast']!.text =
        (data['breakfast'] ?? '') as String;
        _menuControllers[day]!['Lunch']!.text =
        (data['lunch'] ?? '') as String;
        _menuControllers[day]!['Dinner']!.text =
        (data['dinner'] ?? '') as String;
      }

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load menu: $e')),
      );
    }
  }

  Future<void> _saveMenu() async {
    final db = FirebaseFirestore.instance;

    try {
      for (final entry in _menuControllers.entries) {
        final day = entry.key; // 'Mon', 'Tue', etc.
        final meals = entry.value;

        await db.collection('messMenu').doc(day).set({
          'breakfast': meals['Breakfast']!.text.trim(),
          'lunch': meals['Lunch']!.text.trim(),
          'dinner': meals['Dinner']!.text.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: AppColors.successGreen.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppColors.successGreen,
                  ),
                ),
                const SizedBox(width: 12),
                const Text('Menu Saved!'),
              ],
            ),
            content: const Text(
              'The weekly mess menu has been updated successfully.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text(
                  'OK',
                  style: TextStyle(color: AppColors.primaryRed),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save menu: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Mess Menu'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primaryRed,
          labelColor: AppColors.primaryRed,
          unselectedLabelColor: AppColors.secondaryGrey,
          labelStyle: AppTextStyles.bodyMedium(context).copyWith(
            fontWeight: FontWeight.w600,
          ),
          tabs:
          _menuControllers.keys.map((day) => Tab(text: day)).toList(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _menuControllers.entries.map((entry) {
                return _buildDayMenuForm(entry.key, entry.value);
              }).toList(),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkCardBackground
                  : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: AppButtons.primaryButton(
              text: 'Save Menu',
              onPressed: _saveMenu,
              context: context,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayMenuForm(
      String day, Map<String, TextEditingController> meals) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$day\'s Menu',
            style: AppTextStyles.heading2(context),
          ),
          const SizedBox(height: 24),
          _buildMealField('Breakfast', meals['Breakfast']!),
          const SizedBox(height: 20),
          _buildMealField('Lunch', meals['Lunch']!),
          const SizedBox(height: 20),
          _buildMealField('Dinner', meals['Dinner']!),
        ],
      ),
    );
  }

  Widget _buildMealField(
      String mealName, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              _getMealIcon(mealName),
              color: AppColors.primaryRed,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              mealName,
              style: AppTextStyles.bodyMedium(context).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: 3,
          decoration: AppDecorations.inputDecoration(
            label: 'Enter $mealName items',
            context: context,
          ),
        ),
      ],
    );
  }

  IconData _getMealIcon(String meal) {
    switch (meal) {
      case 'Breakfast':
        return Icons.wb_sunny;
      case 'Lunch':
        return Icons.lunch_dining;
      case 'Dinner':
        return Icons.dinner_dining;
      default:
        return Icons.restaurant;
    }
  }
}
