import 'package:flutter/material.dart';
import '../models/food_entry.dart';
import '../widgets/food_entry_card.dart';
import '../widgets/macro_item.dart';
import '../constants/app_constants.dart';
import '../utils/date_utils.dart';
import 'logging_modal.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<FoodEntry> todayEntries = [];
  double totalCalories = 0;
  double totalProtein = 0;
  double totalCarbs = 0;
  double totalFat = 0;

  @override
  void initState() {
    super.initState();
    _loadTodayData();
  }

  void _loadTodayData() {
    totalCalories = todayEntries.fold(0, (sum, entry) => sum + entry.calories);
    totalProtein = todayEntries.fold(0, (sum, entry) => sum + entry.protein);
    totalCarbs = todayEntries.fold(0, (sum, entry) => sum + entry.carbs);
    totalFat = todayEntries.fold(0, (sum, entry) => sum + entry.fat);
  }

  void _addFoodEntry(FoodEntry entry) {
    setState(() {
      todayEntries.add(entry);
      _loadTodayData();
    });
  }

  void _showLoggingModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LoggingModal(onFoodLogged: _addFoodEntry),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormatUtils.getCurrentDate(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 30),
              _buildCalorieCard(),
              SizedBox(height: 30),
              _buildFoodLogSection(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showLoggingModal(context),
        backgroundColor: AppColors.primary,
        child: Icon(Icons.restaurant, color: Colors.white, size: 28),
        elevation: 8,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildCalorieCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            totalCalories.toStringAsFixed(0),
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          Text(
            'calories',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w300,
            ),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              MacroItem(
                label: 'Protein',
                value: totalProtein,
                unit: 'g',
                color: AppColors.proteinColor,
              ),
              MacroItem(
                label: 'Carbs',
                value: totalCarbs,
                unit: 'g',
                color: AppColors.carbsColor,
              ),
              MacroItem(
                label: 'Fat',
                value: totalFat,
                unit: 'g',
                color: AppColors.fatColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFoodLogSection() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today\'s Log',
                style: AppTextStyles.title.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Expanded(
            child: todayEntries.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: todayEntries.length,
                    itemBuilder: (context, index) {
                      return FoodEntryCard(entry: todayEntries[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_outlined, size: 64, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            'No meals logged yet',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w300,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tap the plate icon to start logging!',
            style: TextStyle(fontSize: 14, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}
