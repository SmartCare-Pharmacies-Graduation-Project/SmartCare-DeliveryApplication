import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/brand.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../cubits/session_cubit.dart';
import 'reset_password_screen.dart';
import 'widgets/password_field.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    // An expired session arrives as an error before this screen exists.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showError(context.read<SessionCubit>().state);
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showError(SessionState state) {
    if (state.error == null) return;
    showAppDialog(
      context,
      tone: DialogTone.error,
      title: 'تعذّر الدخول',
      message: state.error!,
    );
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    context.read<SessionCubit>().login(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: BlocConsumer<SessionCubit, SessionState>(
          listener: (_, state) => _showError(state),
          builder: (context, state) => ListView(
            padding: EdgeInsets.zero,
            children: [
              const PatternHeader(
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      Icon(Icons.local_pharmacy_rounded,
                          size: 64, color: Colors.white),
                      SizedBox(height: 8),
                      Text('سمارت كير توصيل',
                          style: TextStyle(
                              fontSize: 26, fontWeight: FontWeight.w700)),
                      Text('دواك يوصل لصاحبه بأمان',
                          style: TextStyle(color: Brand.ice)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: FadeSlideIn(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textDirection: TextDirection.ltr,
                          validator: Validators.email,
                          decoration: const InputDecoration(
                            labelText: 'البريد الإلكتروني',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                        ),
                        PasswordField(
                          controller: _password,
                          label: 'كلمة المرور',
                          validator: Validators.required,
                        ),
                        BusyButton(
                          label: 'تسجيل الدخول',
                          busy: state.busy,
                          onPressed: _submit,
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const ResetPasswordScreen(),
                            ),
                          ),
                          child: const Text('نسيت كلمة المرور؟'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
