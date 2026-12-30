import 'package:flutter/material.dart';

import '../../../../../core/theme/brand.dart';
import '../../../data/models/assignment.dart';

/// Animated route from acceptance to the customer's door.
class JourneySteps extends StatelessWidget {
  const JourneySteps({super.key, required this.status});

  final AssignmentStatus status;

  static const _icons = [
    Icons.thumb_up_alt_rounded,
    Icons.local_pharmacy_rounded,
    Icons.delivery_dining_rounded,
    Icons.home_rounded,
  ];

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          spacing: 8,
          children: [
            Row(
              children: [
                for (var i = 0; i < _icons.length; i++) ...[
                  if (i > 0)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        height: 4,
                        color: i < status.index ? Brand.blue : Brand.line,
                      ),
                    ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < status.index ? Brand.blue : Brand.line,
                    ),
                    child: Icon(_icons[i], color: Colors.white, size: 20),
                  ),
                ],
              ],
            ),
            Text(status.label,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      );
}
