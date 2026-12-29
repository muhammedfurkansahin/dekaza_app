import 'package:flutter/material.dart';

/// Gelir ve gider kategorileri. `id` veritabanında saklanır, değiştirilmemeli.
class Category {
  final String id;
  final String name;
  final IconData icon;

  /// Grafik paletindeki sabit renk sırası (bkz. `AppColors.series`).
  final int slot;
  const Category(this.id, this.name, this.icon, this.slot);
}

/// Bakiye düzeltmeleri: hesap bakiyesini etkiler ama gelir/gider sayılmaz.
const balanceCategoryId = 'baslangic';

const expenseCategories = <Category>[
  Category('gida', 'Gıda', Icons.restaurant_rounded, 1),
  Category('alisveris', 'Alışveriş', Icons.shopping_bag_rounded, 4),
  Category('ulasim', 'Ulaşım', Icons.directions_bus_rounded, 0),
  Category('fatura', 'Fatura', Icons.receipt_long_rounded, 3),
  Category('ev', 'Ev ve kira', Icons.home_rounded, 6),
  Category('abonelik', 'Abonelik', Icons.autorenew_rounded, 7),
  Category('saglik', 'Sağlık', Icons.medical_services_rounded, 2),
  Category('egitim', 'Eğitim', Icons.school_rounded, 5),
  Category('eglence', 'Eğlence', Icons.movie_rounded, 4),
  Category('genel', 'Genel', Icons.category_rounded, 2),
  Category('diger', 'Diğer', Icons.more_horiz_rounded, 6),
];

const incomeCategories = <Category>[
  Category('maas', 'Maaş', Icons.work_rounded, 2),
  Category('ek_gelir', 'Ek gelir', Icons.add_business_rounded, 0),
  Category('yatirim', 'Yatırım', Icons.trending_up_rounded, 6),
  Category('hediye', 'Hediye', Icons.card_giftcard_rounded, 4),
  Category('iade', 'İade', Icons.undo_rounded, 3),
  Category('genel', 'Genel', Icons.category_rounded, 5),
  Category('diger', 'Diğer', Icons.more_horiz_rounded, 1),
];

const _balance = Category(balanceCategoryId, 'Bakiye düzeltmesi', Icons.tune_rounded, 0);

Category categoryById(String id, {bool income = false}) {
  if (id == balanceCategoryId) return _balance;
  final first = income ? incomeCategories : expenseCategories;
  final second = income ? expenseCategories : incomeCategories;
  for (final c in [...first, ...second]) {
    if (c.id == id) return c;
  }
  return Category(id, 'Genel', Icons.category_rounded, 2);
}
