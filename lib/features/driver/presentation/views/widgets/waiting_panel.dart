import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/brand.dart';
import '../../../../../core/widgets/motion.dart';
import '../../../../../core/widgets/ui_kit.dart';
import '../../../data/models/driver_profile.dart';
import '../../cubits/duty_cubit.dart';

/// Empty orders state: tells the rider whether offers can reach them.
class WaitingPanel extends StatelessWidget {
  const WaitingPanel({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<DutyCubit, DutyState>(
    builder: (context, state) {
      final profile = state.profile;
      final online = profile?.shift == ShiftStatus.online;
      final sentAt = state.sentAt;
      final located =
          state.locationWarning == null &&
          sentAt != null &&
          DateTime.now().difference(sentAt) < const Duration(minutes: 5);
      final hasRoom =
          profile != null && profile.activeOrders < profile.maxActiveOrders;
      return Column(
        children: [
          Radar(active: online && located),
          Text(
            online ? 'بندوّر لك على طلبات…' : 'أنت مش متاح دلوقتي',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Panel(
            child: Column(
              children: [
                _Check('متاح لاستقبال الطلبات', online),
                _Check('موقعك وصل للخادم', located),
                _Check('عندك مكان لطلب جديد', hasRoom),
                const Divider(),
                const Text(
                  'العروض بتوصل لأقرب مندوب من الصيدلية. '
                  'لو كل العلامات خضرا ومفيش عروض، كلّم التشغيل.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Brand.muted),
                ),
              ],
            ),
          ),
          if (profile != null && !online)
            BusyButton(
              label: 'ابدأ استقبال الطلبات',
              busy: state.busy,
              onPressed: () =>
                  context.read<DutyCubit>().setShift(ShiftStatus.online),
            ),
        ],
      );
    },
  );
}

class _Check extends StatelessWidget {
  const _Check(this.label, this.ok);

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      spacing: 10,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
            key: ValueKey(ok),
            color: ok ? Brand.success : Brand.danger,
          ),
        ),
        Text(label),
      ],
    ),
  );
}
