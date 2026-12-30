import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../data/repositories/session_repository.dart';
import '../cubits/password_cubit.dart';
import 'widgets/password_field.dart';

/// Forgot-password flow: email, then code, then new password.
class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (context) => PasswordCubit(context.read<SessionRepository>()),
        child: const _ResetForm(),
      );
}

class _ResetForm extends StatefulWidget {
  const _ResetForm();

  @override
  State<_ResetForm> createState() => _ResetFormState();
}

class _ResetFormState extends State<_ResetForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _onState(BuildContext context, PasswordState state) async {
    final done = state.step == ResetStep.done;
    final message = state.error ?? state.info;
    if (!done && message == null) return;
    await showAppDialog(
      context,
      tone: state.error != null ? DialogTone.error : DialogTone.success,
      title: state.error != null ? 'حصلت مشكلة' : 'تم',
      message: message ?? 'كلمة المرور اتغيرت، سجّل دخول بيها.',
    );
    if (done && context.mounted) Navigator.pop(context);
  }

  void _submit(PasswordState state) {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<PasswordCubit>();
    switch (state.step) {
      case ResetStep.email:
        cubit.sendCode(_email.text);
      case ResetStep.code:
        cubit.confirm(_code.text);
      case ResetStep.password:
        cubit.reset(_password.text);
      case ResetStep.done:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('استرجاع كلمة المرور')),
        body: BlocConsumer<PasswordCubit, PasswordState>(
          listener: _onState,
          builder: (context, state) => Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: switch (state.step) {
                    ResetStep.email => TextFormField(
                        key: const ValueKey('email'),
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textDirection: TextDirection.ltr,
                        validator: Validators.email,
                        decoration: const InputDecoration(
                          labelText: 'البريد الإلكتروني',
                        ),
                      ),
                    ResetStep.code => TextFormField(
                        key: const ValueKey('code'),
                        controller: _code,
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        validator: Validators.required,
                        decoration: InputDecoration(
                          labelText: 'الكود المرسل إلى ${state.email}',
                        ),
                      ),
                    _ => PasswordField(
                        key: const ValueKey('password'),
                        controller: _password,
                        label: 'كلمة المرور الجديدة',
                        validator: Validators.newPassword,
                      ),
                  },
                ),
                const SizedBox(height: 20),
                BusyButton(
                  label: switch (state.step) {
                    ResetStep.email => 'ابعت الكود',
                    ResetStep.code => 'تأكيد الكود',
                    _ => 'حفظ كلمة المرور',
                  },
                  busy: state.busy,
                  onPressed: () => _submit(state),
                ),
                if (state.step == ResetStep.code)
                  TextButton(
                    onPressed: state.busy
                        ? null
                        : context.read<PasswordCubit>().resend,
                    child: const Text('إعادة إرسال الكود'),
                  ),
              ],
            ),
          ),
        ),
      );
}
