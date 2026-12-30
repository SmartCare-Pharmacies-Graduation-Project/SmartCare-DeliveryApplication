import 'package:flutter/material.dart';

import '../../../../../core/theme/brand.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/ui_kit.dart';
import '../../../data/models/driver_profile.dart';

/// Cash ring and order slots.
class DutyStats extends StatelessWidget {
  const DutyStats({super.key, required this.profile});

  final DriverProfile profile;

  @override
  Widget build(BuildContext context) {
    final used = profile.cashLimit > 0
        ? (profile.cashInHand / profile.cashLimit).clamp(0.0, 1.0)
        : 0.0;
    return Panel(
      child: Row(
        spacing: 18,
        children: [
          SizedBox.square(
            dimension: 104,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: used),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, value, _) => Stack(
                fit: StackFit.expand,
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: value,
                    strokeWidth: 11,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Brand.blush,
                    color: value > .85 ? Brand.warning : Brand.blue,
                  ),
                  Center(
                    child: Text(
                      '${(value * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                const Text(
                  'الكاش اللي معاك',
                  style: TextStyle(color: Brand.muted),
                ),
                Text(
                  money(profile.cashInHand),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'من ${money(profile.cashLimit)}',
                  style: const TextStyle(color: Brand.muted),
                ),
                const SizedBox(height: 6),
                Row(
                  spacing: 6,
                  children: [
                    for (var i = 0; i < profile.maxActiveOrders; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < profile.activeOrders
                              ? Brand.blue
                              : Brand.blush,
                        ),
                        child: Icon(
                          Icons.medication_rounded,
                          size: 18,
                          color: i < profile.activeOrders
                              ? Colors.white
                              : Brand.pink,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
