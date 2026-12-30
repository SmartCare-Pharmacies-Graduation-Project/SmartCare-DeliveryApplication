import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/assignment.dart';
import '../../cubits/assignments_cubit.dart';

Future<void> showFailureSheet(BuildContext context, String id) async {
  final cubit = context.read<AssignmentsCubit>();
  final reason = await showModalBottomSheet<FailureReason>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('إيه المشكلة؟'),
          for (final reason in FailureReason.values)
            ListTile(
              title: Text(reason.label),
              onTap: () => Navigator.pop(sheet, reason),
            ),
        ],
      ),
    ),
  );
  if (reason != null) await cubit.fail(id, reason, null);
}
