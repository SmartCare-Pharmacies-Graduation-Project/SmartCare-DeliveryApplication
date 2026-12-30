import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/ui_kit.dart';
import '../../../data/models/assignment.dart';
import '../../cubits/assignments_cubit.dart';

Future<void> showCompletionSheet(BuildContext context, Assignment assignment) {
  final cubit = context.read<AssignmentsCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) =>
        BlocProvider.value(value: cubit, child: _CompletionForm(assignment)),
  );
}

class _CompletionForm extends StatefulWidget {
  const _CompletionForm(this.assignment);

  final Assignment assignment;

  @override
  State<_CompletionForm> createState() => _CompletionFormState();
}

class _CompletionFormState extends State<_CompletionForm> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  bool _cashReceived = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final a = widget.assignment;
    final done = await context.read<AssignmentsCubit>().complete(
      a.id,
      _code.text,
      a.cashToCollect,
    );
    if (done && mounted) {
      // The success dialog may be on top, so remove this sheet specifically.
      final route = ModalRoute.of(context);
      if (route != null) Navigator.of(context).removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cash = widget.assignment.cashToCollect;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const Text('اطلب كود الاستلام من العميل'),
            TextFormField(
              controller: _code,
              autofocus: true,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, letterSpacing: 10),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              validator: (v) => v?.length == 6 ? null : 'الكود مكون من ٦ أرقام',
            ),
            if (cash > 0)
              CheckboxListTile(
                value: _cashReceived,
                title: Text('استلمت ${money(cash)} كاش'),
                onChanged: (v) => setState(() => _cashReceived = v ?? false),
              ),
            BlocBuilder<AssignmentsCubit, AssignmentsState>(
              builder: (_, state) => BusyButton(
                label: 'تأكيد التسليم',
                busy: state.busyId != null,
                enabled: cash == 0 || _cashReceived,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
