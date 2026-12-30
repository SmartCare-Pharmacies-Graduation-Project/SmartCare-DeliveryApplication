import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/brand.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../cubits/assignments_cubit.dart';
import '../cubits/duty_cubit.dart';
import '../cubits/notice.dart';
import 'account_tab.dart';
import 'earnings_tab.dart';
import 'home_tab.dart';
import 'orders_tab.dart';

/// Tabs, plus the single place where rider notices become dialogs.
class DriverShell extends StatefulWidget {
  const DriverShell({super.key});

  @override
  State<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends State<DriverShell> with WidgetsBindingObserver {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    context.read<DutyCubit>().refresh();
    context.read<AssignmentsCubit>().refresh();
  }

  void _show(Notice notice) => showAppDialog(
    context,
    tone: notice.tone,
    title: notice.title,
    message: notice.message,
  );

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<DutyCubit, DutyState>(
        listenWhen: (a, b) => a.notice != b.notice,
        listener: (_, state) => _show(state.notice!),
      ),
      BlocListener<AssignmentsCubit, AssignmentsState>(
        listenWhen: (a, b) => a.notice != b.notice,
        listener: (_, state) => _show(state.notice!),
      ),
      BlocListener<AssignmentsCubit, AssignmentsState>(
        listenWhen: (a, b) => a.changes != b.changes,
        listener: (context, _) => context.read<DutyCubit>().refresh(),
      ),
    ],
    child: Scaffold(
      body: _FadeOnChange(
        tab: _tab,
        child: IndexedStack(
          index: _tab,
          children: [
            // Hidden tabs stop animating to save the rider's battery.
            for (final (i, page) in const [
              HomeTab(),
              OrdersTab(),
              EarningsTab(),
              AccountTab(),
            ].indexed)
              TickerMode(enabled: i == _tab, child: page),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: Brand.shadow,
          ),
          // The outer SafeArea already handles the system inset.
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: NavigationBar(
              selectedIndex: _tab,
              backgroundColor: Colors.white,
              indicatorColor: Brand.blush,
              elevation: 0,
              animationDuration: const Duration(milliseconds: 500),
              onDestinationSelected: (i) => setState(() => _tab = i),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'الرئيسية',
                ),
                NavigationDestination(
                  icon: BlocSelector<AssignmentsCubit, AssignmentsState, int>(
                    selector: (s) => s.items.length,
                    builder: (_, count) => Badge.count(
                      count: count,
                      isLabelVisible: count > 0,
                      child: const Icon(Icons.delivery_dining_rounded),
                    ),
                  ),
                  label: 'الطلبات',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  label: 'الأرباح',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  label: 'حسابي',
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Dips and recovers on tab change without rebuilding the tabs.
class _FadeOnChange extends StatelessWidget {
  const _FadeOnChange({required this.tab, required this.child});

  final int tab;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: tab.toDouble()),
    duration: const Duration(milliseconds: 300),
    child: child,
    builder: (_, value, child) => Opacity(
      opacity: 1 - 0.6 * (value - tab).abs().clamp(0.0, 1.0),
      child: child,
    ),
  );
}
