import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'Calorie Logger';

  // use: flutter run --dart-define=OPENAI_API_KEY=your_key
  static const String openAIApiKey =
      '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';

  static const Duration apiTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;
}

class AppColors {
  static final Color primary = Colors.green[600]!;
  static const Color background = Colors.white;
  static final Color backgroundSecondary = Colors.grey[50]!;
  static final Color textPrimary = Colors.grey[800]!;
  static final Color textSecondary = Colors.grey[600]!;
  static final Color textTertiary = Colors.grey[500]!;
  static final Color divider = Colors.grey[300]!;

  static const Color proteinColor = Colors.blue;
  static const Color carbsColor = Colors.orange;
  static const Color fatColor = Colors.purple;
}

class AppTextStyles {
  static const TextStyle heading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body = TextStyle(fontSize: 14);

  static const TextStyle caption = TextStyle(fontSize: 12);
}
