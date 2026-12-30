import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/ui_kit.dart';
import '../cubits/assignments_cubit.dart';
import 'widgets/assignment_card.dart';

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('طلباتي')),
        body: BlocBuilder<AssignmentsCubit, AssignmentsState>(
          builder: (context, state) {
            final cubit = context.read<AssignmentsCubit>();
            if (state.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            return RefreshIndicator(
              onRefresh: cubit.refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (state.error != null)
                    Panel(child: Text(state.error!)),
                  if (state.items.isEmpty)
                    const EmptyState(
                      icon: Icons.inbox_rounded,
                      text: 'مفيش طلبات دلوقتي. خليك متاح وهتوصلك العروض.',
                    ),
                  for (final (i, item) in state.items.indexed)
                    FadeSlideIn(
                      key: ValueKey(item.id),
                      index: i,
                      child: AssignmentCard(
                        assignment: item,
                        busy: state.busyId == item.id,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      );
}
