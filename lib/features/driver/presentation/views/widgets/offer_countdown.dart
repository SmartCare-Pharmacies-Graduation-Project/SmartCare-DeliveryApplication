import 'package:flutter/material.dart';

import '../../../../../core/theme/brand.dart';

class OfferCountdown extends StatelessWidget {
  const OfferCountdown({super.key, required this.expiresAt});

  final DateTime expiresAt;

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
        stream: Stream.periodic(const Duration(seconds: 1), (i) => i),
        builder: (_, _) {
          final left = expiresAt.difference(DateTime.now().toUtc()).inSeconds;
          final seconds = left < 0 ? 0 : left;
          // The server's offer window is 60 seconds by default.
          return Column(
            children: [
              LinearProgressIndicator(
                value: (seconds / 60).clamp(0.0, 1.0),
                color: seconds <= 15 ? Brand.danger : Brand.blue,
                minHeight: 6,
              ),
              const SizedBox(height: 4),
              Text(seconds == 0 ? 'انتهى العرض' : 'باقي $seconds ثانية'),
            ],
          );
        },
      );
}
