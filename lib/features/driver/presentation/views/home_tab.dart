import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/brand.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../data/models/driver_profile.dart';
import '../cubits/duty_cubit.dart';
import 'widgets/duty_stats.dart';
import 'widgets/rider_map.dart';
import 'widgets/shift_switch.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<DutyCubit, DutyState>(
    builder: (context, state) {
      final cubit = context.read<DutyCubit>();
      final profile = state.profile;
      if (profile == null) {
        return Center(
          child: state.error == null
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    EmptyState(
                      icon: Icons.cloud_off_rounded,
                      text: state.error!,
                    ),
                    TextButton(
                      onPressed: cubit.refresh,
                      child: const Text('حاول تاني'),
                    ),
                  ],
                ),
        );
      }
      return RefreshIndicator(
        onRefresh: cubit.refresh,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(profile: profile, busy: state.busy),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (profile.isSuspended)
                    _Warning('حسابك موقوف: ${profile.suspensionReason ?? ''}'),
                  if (state.locationWarning != null)
                    _Warning(state.locationWarning!),
                  FadeSlideIn(child: DutyStats(profile: profile)),
                  FadeSlideIn(
                    index: 2,
                    child: RiderMap(position: state.position),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.profile, required this.busy});

  final DriverProfile profile;
  final bool busy;

  @override
  Widget build(BuildContext context) => PatternHeader(
    child: SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            'أهلاً ${profile.name}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          Text(switch (profile.shift) {
            ShiftStatus.online => 'أنت متاح وبتستقبل طلبات',
            ShiftStatus.onBreak => 'أنت في استراحة',
            ShiftStatus.offline => 'أنت خارج الخدمة',
          }),
          ShiftSwitch(
            value: profile.shift,
            onChanged: busy ? null : context.read<DutyCubit>().setShift,
          ),
        ],
      ),
    ),
  );
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Panel(
    child: Row(
      spacing: 12,
      children: [
        const Icon(Icons.warning_amber_rounded, color: Brand.warning),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
