import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../../auth/presentation/cubits/session_cubit.dart';
import '../../../auth/presentation/views/change_password_screen.dart';
import '../cubits/assignments_cubit.dart';
import '../cubits/duty_cubit.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  Future<void> _logout(BuildContext context) async {
    final session = context.read<SessionCubit>();
    final sure = await showAppDialog(
      context,
      tone: DialogTone.warning,
      title: 'تسجيل الخروج',
      message: 'لو عليك طلبات شغالة، خلّصها الأول. متأكد؟',
      confirmLabel: 'خروج',
      cancelLabel: 'رجوع',
    );
    if (sure) await session.logout();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('حسابي')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            BlocBuilder<DutyCubit, DutyState>(
              builder: (_, state) => Panel(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(state.profile?.name ?? '...'),
                  subtitle: Text(state.profile?.phone ?? ''),
                ),
              ),
            ),
            BlocBuilder<AssignmentsCubit, AssignmentsState>(
              builder: (context, state) => Panel(
                child: SwitchListTile(
                  title: const Text('قبول الطلبات تلقائياً'),
                  subtitle: const Text('أي عرض يوصلك هيتقبل على طول'),
                  value: state.autoAccept,
                  onChanged: context.read<AssignmentsCubit>().setAutoAccept,
                ),
              ),
            ),
            Panel(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const ChangePasswordScreen(),
                ),
              ),
              child: const Text('تغيير كلمة المرور'),
            ),
            Panel(
              onTap: () => _logout(context),
              child: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      );
}
