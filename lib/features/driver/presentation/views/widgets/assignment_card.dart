import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/brand.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/ui_kit.dart';
import '../../../data/models/assignment.dart';
import '../../cubits/assignments_cubit.dart';
import '../assignment_screen.dart';
import 'offer_countdown.dart';

class AssignmentCard extends StatelessWidget {
  const AssignmentCard({
    super.key,
    required this.assignment,
    required this.busy,
  });

  final Assignment assignment;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final a = assignment;
    final offered = a.status == AssignmentStatus.offered;
    final cubit = context.read<AssignmentsCubit>();
    return Panel(
      onTap: offered
          ? null
          : () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => AssignmentScreen(id: a.id),
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${a.status.label}  #${a.shortOrderId}',
            style: const TextStyle(
              color: Brand.blue,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            a.store.name ?? 'الصيدلية',
            style: const TextStyle(fontSize: 17),
          ),
          if (a.store.address != null)
            Text(a.store.address!, style: const TextStyle(color: Brand.muted)),
          const Divider(height: 24),
          LabelValue('ربحك', money(a.earning)),
          LabelValue('المسافة', km(a.distanceKm)),
          LabelValue(
            'تحصيل كاش',
            a.cashToCollect > 0 ? money(a.cashToCollect) : 'مدفوع',
          ),
          if (offered) ...[
            const SizedBox(height: 8),
            OfferCountdown(expiresAt: a.offerExpiresAt),
            const SizedBox(height: 12),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => cubit.act(a.id, DriverAction.reject),
                    child: const Text('رفض'),
                  ),
                ),
                Expanded(
                  child: BusyButton(
                    label: 'قبول الطلب',
                    busy: busy,
                    onPressed: () => cubit.act(a.id, DriverAction.accept),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
