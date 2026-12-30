import 'package:dio/dio.dart';

enum FailureKind {
  network,
  timeout,
  unauthorized,
  rejected,
  conflict,
  server,
  unknown,
}

/// The single error type that crosses layers. [message] is ready to show (Arabic).
class AppFailure implements Exception {
  const AppFailure(this.message, [this.kind = FailureKind.unknown]);

  final String message;
  final FailureKind kind;

  static AppFailure from(Object error) {
    if (error is AppFailure) return error;
    if (error is! DioException) {
      return const AppFailure('حصل خطأ غير متوقع، حاول مرة أخرى.');
    }
    switch (error.type) {
      case DioExceptionType.connectionError:
        return const AppFailure(
          'مفيش اتصال بالإنترنت. راجع الشبكة وحاول تاني.',
          FailureKind.network,
        );
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const AppFailure(
          'الخادم بياخد وقت طويل في الرد. حاول تاني.',
          FailureKind.timeout,
        );
      case DioExceptionType.badResponse:
        return _fromResponse(error.response);
      default:
        return const AppFailure('تعذّر إتمام الطلب، حاول مرة أخرى.');
    }
  }

  static AppFailure _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode ?? 0;
    final body = response?.data;
    String? serverMessage;
    if (body is Map) {
      final errors = body['errorsBag'];
      // Server errors carry internals in errorsBag, so read it for 4xx only.
      if (status < 500 && errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) serverMessage = '${first.first}';
      }
      serverMessage ??= body['message'] as String?;
    }

    if (status >= 500) {
      return const AppFailure(
        'في مشكلة في الخادم، حاول بعد شوية.',
        FailureKind.server,
      );
    }
    if (status == 429) {
      return const AppFailure(
        'طلبات كتير ورا بعض. استنى دقيقة.',
        FailureKind.rejected,
      );
    }
    final kind = switch (status) {
      401 => FailureKind.unauthorized,
      409 => FailureKind.conflict,
      _ => FailureKind.rejected,
    };
    return AppFailure(translate(serverMessage, status), kind);
  }

  static const _known = <String, String>{
    'invalid username or password': 'البريد أو كلمة المرور غير صحيحة.',
    'confirm your email': 'فعّل بريدك الإلكتروني الأول.',
    'account is locked': 'الحساب مقفول. تواصل مع الدعم.',
    'reset code': 'الكود غير صحيح أو انتهت صلاحيته.',
    'maximum attempts': 'وصلت لأقصى عدد محاولات. اطلب كود جديد.',
    'user not found': 'مفيش حساب بالبريد ده.',
    'driver not found': 'الحساب ده مش مسجل كمندوب توصيل.',
    'suspended drivers': 'حسابك موقوف حالياً. تواصل مع الإدارة.',
    'before going offline':
        'خلّص طلباتك الحالية أو اتركها قبل الخروج من الخدمة.',
    'only online drivers': 'لازم تكون متاح علشان تاخد استراحة.',
    'must be online': 'لازم تكون متاح علشان تقبل الطلبات.',
    'offer has expired': 'انتهى وقت العرض.',
    'location is out of date': 'موقعك قديم. تأكد إن الـ GPS شغال وحاول تاني.',
    'close enough to the pharmacy':
        'لسه بعيد عن الصيدلية. قرّب أكتر (٢٠٠ متر).',
    'close enough to the customer': 'لسه بعيد عن العميل. قرّب أكتر (٢٠٠ متر).',
    'wrong delivery code': 'كود الاستلام غلط. اطلبه من العميل تاني.',
    'too many wrong codes': 'محاولات كتير غلط. تواصل مع الدعم لفتح الطلب.',
    'mark your arrival': 'سجّل وصولك للعميل الأول.',
    'not allowed while': 'حالة الطلب اتغيرت. حدّث الشاشة.',
    'changed while you were working': 'الطلب اتحدّث. حدّث الشاشة وحاول تاني.',
    'assignment not found': 'الطلب لم يعد متاحاً.',
  };

  static String translate(String? message, int status) {
    final lower = message?.toLowerCase() ?? '';
    for (final entry in _known.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    final cash = RegExp(r'collect exactly ([\d.,]+)').firstMatch(lower);
    if (cash != null) {
      return 'المبلغ المطلوب تحصيله بالظبط ${cash[1]!.replaceAll(RegExp(r'\.$'), '')} ج.م';
    }
    if (status == 401) return 'انتهت الجلسة، سجّل دخول من جديد.';
    if (status == 403) return 'مش مسموح لحسابك بالعملية دي.';
    return 'تعذّر تنفيذ العملية. راجع البيانات وحاول تاني.';
  }
}
