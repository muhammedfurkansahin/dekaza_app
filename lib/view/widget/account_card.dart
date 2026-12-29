import 'package:flutter/material.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/database/card_database.dart';

const accountColors = [
  Color(0xFFD62E3C), Color(0xFF6B2135), Color(0xFF1F5FB0), Color(0xFF00766D), //
  Color(0xFF5B3FC4), Color(0xFFB2500F), Color(0xFF2F3B4C), Color(0xFFB4336B),
];

const accountKinds = {'kart': 'Kart', 'banka': 'Banka hesabı', 'nakit': 'Nakit'};

String lastDigits(String number) => number.length > 4 ? number.substring(number.length - 4) : number;

/// Logodaki çizgi kartın dolu hali: çip, kesik çizgiler ve iç içe iki daire.
class AccountCard extends StatelessWidget {
  final String name, kind, number, expiry;
  final double balance;
  final Color color;
  final VoidCallback? onTap;
  const AccountCard({
    super.key,
    required this.name,
    required this.kind,
    required this.number,
    required this.expiry,
    required this.balance,
    required this.color,
    this.onTap,
  });

  AccountCard.of(Account a, {super.key, this.onTap})
      : name = a.cardName,
        kind = a.kind,
        number = a.cardNumber,
        expiry = a.expiryDate,
        balance = a.balance,
        color = Color(a.cardColor);

  @override
  Widget build(BuildContext context) {
    // Açık renkli eski kartlarda da yazı okunur kalsın.
    final base = HSLColor.fromColor(color);
    final bg = base.lightness > .45 ? base.withLightness(.42).toColor() : color;
    const white = Colors.white;
    final soft = white.withValues(alpha: .8);
    final last = lastDigits(number);
    return Semantics(
      button: onTap != null,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AspectRatio(
            aspectRatio: 1.586,
            child: CustomPaint(
              painter: _CardArt(kind),
              child: LayoutBuilder(
                builder: (context, box) {
                  final k = box.maxWidth / 340;
                  return Padding(
                    padding: EdgeInsets.all(20 * k),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.t.titleMedium!.copyWith(color: white, fontSize: 17 * k)),
                      Text(accountKinds[kind] ?? 'Kart',
                          style: context.t.bodySmall!.copyWith(color: soft, fontSize: 12.5 * k)),
                      const Spacer(),
                      FittedBox(
                        child: Text(money(balance),
                            style: context.t.displaySmall!.copyWith(color: white, fontSize: 32 * k)),
                      ),
                      SizedBox(height: 8 * k),
                      Text([if (last.isNotEmpty) '•••• $last', if (expiry.isNotEmpty) expiry].join('    '),
                          style: context.t.labelMedium!.copyWith(color: soft, fontSize: 13 * k, letterSpacing: 1)),
                    ]),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardArt extends CustomPainter {
  final String kind;
  _CardArt(this.kind);

  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 340;
    final line = Paint()
      ..color = Colors.white.withValues(alpha: .55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * k
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Logodaki ağ çizgileri
    final web = Paint()
      ..color = Colors.white.withValues(alpha: .07)
      ..strokeWidth = 3 * k
      ..strokeCap = StrokeCap.round;
    for (final l in const [
      (.42, -.05, .98, .72), (.60, 1.05, 1.04, .30), (.34, .55, .80, -.05), (.52, .30, .62, 1.05), (.70, .10, 1.05, .52), //
    ]) {
      canvas.drawLine(Offset(l.$1 * s.width, l.$2 * s.height), Offset(l.$3 * s.width, l.$4 * s.height), web);
    }
    if (kind != 'nakit') {
      final chip = Rect.fromLTWH(s.width - 62 * k, 22 * k, 40 * k, 29 * k);
      canvas.drawRRect(RRect.fromRectAndRadius(chip, Radius.circular(8 * k)), line);
      canvas.drawLine(Offset(chip.left + 13 * k, chip.top), Offset(chip.left + 13 * k, chip.bottom), line);
      canvas.drawLine(Offset(chip.left, chip.center.dy), Offset(chip.left + 13 * k, chip.center.dy), line);
      canvas.drawLine(Offset(chip.right, chip.center.dy), Offset(chip.right - 13 * k, chip.center.dy), line);
    }
    final r = 14 * k;
    final a = Offset(s.width - 54 * k, s.height - 34 * k);
    final both = Path.combine(
      PathOperation.union,
      Path()..addOval(Rect.fromCircle(center: a, radius: r)),
      Path()..addOval(Rect.fromCircle(center: a.translate(18 * k, 0), radius: r)),
    );
    canvas.drawPath(both, Paint()..color = Colors.white.withValues(alpha: .2));
    canvas.drawPath(both, line);
  }

  @override
  bool shouldRepaint(_CardArt old) => old.kind != kind;
}
