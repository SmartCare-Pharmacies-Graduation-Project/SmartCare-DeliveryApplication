import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../cubits/assignments_cubit.dart';
import '../cubits/earnings_cubit.dart';

class EarningsTab extends StatelessWidget {
  const EarningsTab({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocListener<AssignmentsCubit, AssignmentsState>(
        listenWhen: (a, b) => a.changes != b.changes,
        listener: (context, _) => context.read<EarningsCubit>().load(),
        child: Scaffold(
          appBar: AppBar(title: const Text('أرباحي')),
          body: BlocBuilder<EarningsCubit, EarningsState>(
            builder: (context, state) {
              final cubit = context.read<EarningsCubit>();
              final data = state.data;
              return RefreshIndicator(
                onRefresh: cubit.load,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    SegmentedButton<EarningsRange>(
                      showSelectedIcon: false,
                      segments: [
                        for (final r in EarningsRange.values)
                          ButtonSegment(value: r, label: Text(r.label)),
                      ],
                      selected: {state.range},
                      onSelectionChanged: (s) => cubit.load(s.first),
                    ),
                    const SizedBox(height: 16),
                    if (state.error != null)
                      EmptyState(
                        icon: Icons.cloud_off_rounded,
                        text: state.error!,
                      )
                    else if (data == null)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      PatternHeader(
                        child: Column(
                          children: [
                            const Text('صافي أرباحك'),
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: data.earnings),
                              duration: const Duration(milliseconds: 700),
                              builder: (_, value, _) => Text(
                                money(value),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Panel(
                        child: Column(
                          children: [
                            LabelValue('عدد التوصيلات', '${data.deliveries}'),
                            LabelValue('كاش حصّلته', money(data.cashCollected)),
                            LabelValue('المسافة', km(data.distanceKm)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      );
}
