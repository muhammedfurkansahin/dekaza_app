import 'package:flutter/material.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/categories.dart';

/// Grafik ve listelerin oturduğu yüzey.
class Panel extends StatelessWidget {
  final String? title;
  final String? note;
  final Widget? trailing;
  final Widget child;
  const Panel({super.key, this.title, this.note, this.trailing, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        decoration: BoxDecoration(color: context.c.surface, borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (title != null)
            Row(children: [
              Expanded(child: Text(title!, style: context.t.titleLarge)),
              if (trailing != null) trailing!,
            ]),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(note!, style: context.t.bodyMedium!.copyWith(color: context.c.muted)),
            ),
          if (title != null) const SizedBox(height: 18),
          child,
        ]),
      );
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionHeader(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 8, 6),
        child: Row(children: [
          Expanded(child: Text(title, style: context.t.titleLarge)),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)) else const SizedBox(height: 40),
        ]),
      );
}

class CategoryIcon extends StatelessWidget {
  final Category category;
  final double size;
  const CategoryIcon(this.category, {super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    final color = category.id == balanceCategoryId ? context.c.muted : context.c.series[category.slot];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color.withValues(alpha: .16), borderRadius: BorderRadius.circular(size * .32)),
      child: Icon(category.icon, size: size * .5, color: color),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;
  const EmptyState({super.key, required this.icon, required this.title, required this.body, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
        child: Column(children: [
          Icon(icon, size: 40, color: context.c.expense),
          const SizedBox(height: 12),
          Text(title, style: context.t.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(body, style: context.t.bodyMedium!.copyWith(color: context.c.muted), textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 8),
            TextButton(onPressed: onAction, child: Text(action!)),
          ],
        ]),
      );
}

/// Doluluk çubuğu: bütçe aşımında kırmızı, sınıra yakınken sarı. Durum metinle de yazılır.
class Meter extends StatelessWidget {
  final double value;
  final double limit;
  final double height;
  const Meter({super.key, required this.value, required this.limit, this.height = 8});

  @override
  Widget build(BuildContext context) {
    final r = limit <= 0 ? 0.0 : value / limit;
    final color = r > 1 ? context.c.expense : (r > .85 ? context.c.series[3] : context.c.income);
    return Semantics(
      label: 'Yüzde ${(r * 100).round()} kullanıldı',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: LinearProgressIndicator(
          value: r.clamp(0, 1).toDouble(),
          minHeight: height,
          color: color,
          backgroundColor: color.withValues(alpha: .18),
        ),
      ),
    );
  }
}

/// Bütçe satırı: ad, harcanan / limit ve kalan.
class BudgetRow extends StatelessWidget {
  final String name;
  final double spent;
  final double limit;
  final Widget? leading;
  final VoidCallback? onTap;
  const BudgetRow({super.key, required this.name, required this.spent, required this.limit, this.leading, this.onTap});

  @override
  Widget build(BuildContext context) {
    final left = limit - spent;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(name, style: context.t.titleSmall)),
                Text(left >= 0 ? '${money(left)} kaldı' : '${money(-left)} aşıldı',
                    style: context.t.labelMedium!.copyWith(fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 7),
              Meter(value: spent, limit: limit),
              const SizedBox(height: 5),
              Text('${money(spent)} / ${money(limit)}', style: context.t.labelSmall),
            ]),
          ),
        ]),
      ),
    );
  }
}

class LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const LegendDot(this.color, this.label, {super.key});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 9, height: 9, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Flexible(child: Text(label, style: context.t.labelMedium!.copyWith(color: context.c.muted))),
      ]);
}

/// İki-üç seçenekli geçiş; uygulamadaki tüm sekmeler bunu kullanır.
class Segmented<T> extends StatelessWidget {
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;
  final Color? selectedColor;
  const Segmented({super.key, required this.options, required this.value, required this.onChanged, this.selectedColor});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: context.c.line.withValues(alpha: .7), borderRadius: BorderRadius.circular(15)),
        child: Row(children: [
          for (final o in options.entries)
            Expanded(
              child: Semantics(
                selected: o.key == value,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(o.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: o.key == value ? (selectedColor ?? context.c.surface) : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(o.value,
                        style: context.t.titleSmall!.copyWith(
                            color: o.key == value
                                ? (selectedColor == null ? context.c.ink : Colors.white)
                                : context.c.muted)),
                  ),
                ),
              ),
            ),
        ]),
      );
}

Future<bool> confirm(BuildContext context, {required String title, required String body, required String action}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: context.t.titleLarge),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
        ],
      ),
    ) ??
    false;

void toast(BuildContext context, String message, {SnackBarAction? action}) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message), action: action));

/// Alt sayfaların ortak iskeleti; klavye açıldığında içerik yukarı kayar.
Future<void> showFormSheet(BuildContext context, Widget child) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
          child: child,
        ),
      ),
    );
