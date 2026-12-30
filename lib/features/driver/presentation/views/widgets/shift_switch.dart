import 'package:flutter/material.dart';

import '../../../../../core/theme/brand.dart';
import '../../../data/models/driver_profile.dart';

/// Three-way shift control with a sliding thumb.
class ShiftSwitch extends StatelessWidget {
  const ShiftSwitch({super.key, required this.value, required this.onChanged});

  final ShiftStatus value;
  final ValueChanged<ShiftStatus>? onChanged;

  static const _options = [
    (ShiftStatus.online, 'متاح'),
    (ShiftStatus.onBreak, 'استراحة'),
    (ShiftStatus.offline, 'خارج الخدمة'),
  ];

  @override
  Widget build(BuildContext context) {
    final index = _options.indexWhere((o) => o.$1 == value);
    return Container(
      height: 54,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutBack,
            alignment: AlignmentDirectional(index - 1.0, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: value == ShiftStatus.online
                      ? Brand.blush
                      : Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: Brand.shadow,
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (status, label) in _options)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: status == value,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onChanged == null || status == value
                          ? null
                          : () => onChanged!(status),
                      child: Center(
                        child: Text(
                          label,
                          style: TextStyle(
                            color: status == value ? Brand.navy : Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
