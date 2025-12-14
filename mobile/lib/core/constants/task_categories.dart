import 'package:flutter/material.dart';

enum TaskCategory {
  work,
  study,
  friends,
  family,
  finance,
  shopping,
}

extension TaskCategoryExtension on TaskCategory {
  String get id {
    switch (this) {
      case TaskCategory.work:
        return 'work';
      case TaskCategory.study:
        return 'study';
      case TaskCategory.friends:
        return 'friends';
      case TaskCategory.family:
        return 'family';
      case TaskCategory.finance:
        return 'finance';
      case TaskCategory.shopping:
        return 'shopping';
    }
  }

  String get nameEn {
    switch (this) {
      case TaskCategory.work:
        return 'Work';
      case TaskCategory.study:
        return 'Study';
      case TaskCategory.friends:
        return 'Friends';
      case TaskCategory.family:
        return 'Family';
      case TaskCategory.finance:
        return 'Finance';
      case TaskCategory.shopping:
        return 'Shopping';
    }
  }

  String get nameAr {
    switch (this) {
      case TaskCategory.work:
        return 'عمل';
      case TaskCategory.study:
        return 'دراسة';
      case TaskCategory.friends:
        return 'أصدقاء';
      case TaskCategory.family:
        return 'عائلة';
      case TaskCategory.finance:
        return 'مالية';
      case TaskCategory.shopping:
        return 'مشتريات';
    }
  }

  Color get color {
    switch (this) {
      case TaskCategory.work:
        return const Color(0xFF2196F3); // Blue
      case TaskCategory.study:
        return const Color(0xFF9C27B0); // Purple
      case TaskCategory.friends:
        return const Color(0xFFFF9800); // Orange
      case TaskCategory.family:
        return const Color(0xFFE91E63); // Pink
      case TaskCategory.finance:
        return const Color(0xFF4CAF50); // Green
      case TaskCategory.shopping:
        return const Color(0xFFFF5722); // Deep Orange
    }
  }

  IconData get icon {
    switch (this) {
      case TaskCategory.work:
        return Icons.work_outline;
      case TaskCategory.study:
        return Icons.school_outlined;
      case TaskCategory.friends:
        return Icons.people_outline;
      case TaskCategory.family:
        return Icons.family_restroom_outlined;
      case TaskCategory.finance:
        return Icons.account_balance_wallet_outlined;
      case TaskCategory.shopping:
        return Icons.shopping_cart_outlined;
    }
  }

  static TaskCategory fromId(String id) {
    switch (id) {
      case 'work':
        return TaskCategory.work;
      case 'study':
        return TaskCategory.study;
      case 'friends':
        return TaskCategory.friends;
      case 'family':
        return TaskCategory.family;
      case 'finance':
        return TaskCategory.finance;
      case 'shopping':
        return TaskCategory.shopping;
      default:
        return TaskCategory.work;
    }
  }
}
