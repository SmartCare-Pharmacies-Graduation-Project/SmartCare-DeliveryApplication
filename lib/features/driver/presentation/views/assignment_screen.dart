import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/services/launcher_service.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../data/models/assignment.dart';
import '../cubits/assignments_cubit.dart';
import '../cubits/duty_cubit.dart';
import 'widgets/completion_sheet.dart';
import 'widgets/failure_sheet.dart';
import 'widgets/journey_steps.dart';
import 'widgets/rider_map.dart';

class AssignmentScreen extends StatelessWidget {
  const AssignmentScreen({super.key, required this.id});

  final String id;

  Future<void> _open(BuildContext context, Future<bool> launch) async {
    if (await launch || !context.mounted) return;
    await showAppDialog(
      context,
      tone: DialogTone.error,
      title: 'تنبيه',
      message: 'مقدرناش نفتح التطبيق المطلوب على جهازك.',
    );
  }

  Future<void> _release(BuildContext context) async {
    final cubit = context.read<AssignmentsCubit>();
    final sure = await showAppDialog(
      context,
      tone: DialogTone.warning,
      title: 'تسيب الطلب؟',
      message: 'الطلب هيتعرض على مندوب تاني.',
      confirmLabel: 'أيوه، سيبه',
      cancelLabel: 'رجوع',
    );
    if (sure) await cubit.act(id, DriverAction.release);
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<AssignmentsCubit, AssignmentsState>(
        listenWhen: (a, b) => a.byId(id) != null && b.byId(id) == null,
        // Removes this route even when a dialog is stacked above it.
        listener: (context, _) {
          final route = ModalRoute.of(context);
          if (route != null) Navigator.of(context).removeRoute(route);
        },
        builder: (context, state) {
          final a = state.byId(id);
          if (a == null) return const Scaffold();
          final toStore = a.status.index < AssignmentStatus.pickedUp.index;
          final target = toStore ? a.store : a.customer;
          final busy = state.busyId == id;
          return Scaffold(
            appBar: AppBar(title: Text('طلب #${a.shortOrderId}')),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                JourneySteps(status: a.status),
                if (target.hasPosition)
                  BlocBuilder<DutyCubit, DutyState>(
                    builder: (_, duty) => RiderMap(
                      position: duty.position,
                      destination:
                          LatLng(target.latitude!, target.longitude!),
                    ),
                  ),
                const SizedBox(height: 12),
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Text(target.name ?? (toStore ? 'الصيدلية' : 'العميل'),
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      if (target.address != null) Text(target.address!),
                      if (!toStore && a.addressNotes != null)
                        Text(a.addressNotes!,
                            style: const TextStyle(color: Brand.muted)),
                      Row(
                        spacing: 12,
                        children: [
                          if (target.hasPosition)
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.navigation_rounded),
                                label: const Text('الاتجاهات'),
                                onPressed: () => _open(
                                  context,
                                  Launcher.directions(
                                      target.latitude!, target.longitude!),
                                ),
                              ),
                            ),
                          if (!toStore && a.customerPhone != null)
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.call_rounded),
                                label: const Text('اتصال'),
                                onPressed: () => _open(
                                  context,
                                  Launcher.call(a.customerPhone!),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Panel(
                  child: Column(
                    children: [
                      for (final item in a.items)
                        LabelValue(item.name, '× ${item.quantity}'),
                      const Divider(),
                      LabelValue('تحصيل كاش', money(a.cashToCollect)),
                      LabelValue('ربحك', money(a.earning)),
                    ],
                  ),
                ),
                _NextStep(assignment: a, busy: busy),
                if (a.status.index <= AssignmentStatus.arrivedAtStore.index)
                  TextButton(
                    onPressed: busy ? null : () => _release(context),
                    child: const Text('مش هقدر أكمل الطلب'),
                  )
                else
                  TextButton(
                    onPressed:
                        busy ? null : () => showFailureSheet(context, id),
                    child: const Text('في مشكلة في التسليم'),
                  ),
              ],
            ),
          );
        },
      );
}

class _NextStep extends StatelessWidget {
  const _NextStep({required this.assignment, required this.busy});

  final Assignment assignment;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final (label, action) = switch (assignment.status) {
      AssignmentStatus.accepted => (
          'وصلت الصيدلية',
          DriverAction.arrivedAtStore,
        ),
      AssignmentStatus.arrivedAtStore => (
          'استلمت الطلب',
          DriverAction.pickedUp,
        ),
      AssignmentStatus.pickedUp => (
          'وصلت للعميل',
          DriverAction.arrivedAtCustomer,
        ),
      _ => ('تسليم الطلب', null),
    };
    return BusyButton(
      label: label,
      busy: busy,
      color: action == null ? Brand.success : null,
      onPressed: () => action == null
          ? showCompletionSheet(context, assignment)
          : context.read<AssignmentsCubit>().act(assignment.id, action),
    );
  }
}
