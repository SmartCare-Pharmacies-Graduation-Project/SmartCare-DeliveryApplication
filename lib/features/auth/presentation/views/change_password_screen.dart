import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../data/repositories/session_repository.dart';
import '../cubits/password_cubit.dart';
import '../cubits/session_cubit.dart';
import 'widgets/password_field.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (context) => PasswordCubit(context.read<SessionRepository>()),
        child: const _ChangeForm(),
      );
}

class _ChangeForm extends StatefulWidget {
  const _ChangeForm();

  @override
  State<_ChangeForm> createState() => _ChangeFormState();
}

class _ChangeFormState extends State<_ChangeForm> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _onState(BuildContext context, PasswordState state) async {
    final done = state.step == ResetStep.done;
    if (!done && state.error == null) return;
    final session = context.read<SessionCubit>();
    await showAppDialog(
      context,
      tone: done ? DialogTone.success : DialogTone.error,
      title: done ? 'تم التغيير' : 'تعذّر التغيير',
      message: state.error ?? 'سجّل دخول بكلمة المرور الجديدة.',
    );
    // The server revokes the session after a password change.
    if (done) await session.logout();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('تغيير كلمة المرور')),
        body: BlocConsumer<PasswordCubit, PasswordState>(
          listener: _onState,
          builder: (context, state) => Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                PasswordField(
                  controller: _current,
                  label: 'كلمة المرور الحالية',
                  validator: Validators.required,
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _next,
                  label: 'كلمة المرور الجديدة',
                  validator: Validators.newPassword,
                ),
                const SizedBox(height: 20),
                BusyButton(
                  label: 'حفظ',
                  busy: state.busy,
                  onPressed: () {
                    if (!_form.currentState!.validate()) return;
                    context
                        .read<PasswordCubit>()
                        .change(_current.text, _next.text);
                  },
                ),
              ],
            ),
          ),
        ),
      );
}
