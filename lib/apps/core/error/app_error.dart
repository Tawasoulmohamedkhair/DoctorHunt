import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

enum AppErrorCode {
  network,
  timeout,
  authentication,
  permission,
  validation,
  notFound,
  database,
  unexpected,
}

class AppValidationException implements Exception {
  const AppValidationException();
}

class AppFailure {
  final AppErrorCode code;
  final Object cause;
  final StackTrace stackTrace;

  const AppFailure({
    required this.code,
    required this.cause,
    required this.stackTrace,
  });


  void logDiagnostic(String operation) {
    if (!kDebugMode) return;

    debugPrint('[$operation] failed: ${code.name}');
    debugPrint('Error type: ${cause.runtimeType}');

    if (cause is PostgrestException) {
      final error = cause as PostgrestException;

      debugPrint('Supabase code: ${error.code}');
      debugPrint('Supabase message: ${error.message}');
      debugPrint('Supabase details: ${error.details}');
      debugPrint('Supabase hint: ${error.hint}');
    } else {
      debugPrint('Cause: $cause');
    }

    debugPrintStack(stackTrace: stackTrace);
  }
}

sealed class AppResult<T> {
  const AppResult();
}

class AppSuccess<T> extends AppResult<T> {
  final T value;

  const AppSuccess(this.value);
}

class AppError<T> extends AppResult<T> {
  final AppFailure failure;

  const AppError(this.failure);
}

AppFailure mapAppFailure(Object error, StackTrace stackTrace) => AppFailure(
  code: _classifyError(error),
  cause: error,
  stackTrace: stackTrace,
);

AppErrorCode _classifyError(Object error) {
  if (error is AppValidationException) {
    return AppErrorCode.validation;
  }

  if (error is TimeoutException) {
    return AppErrorCode.timeout;
  }

  if (error is AuthRetryableFetchException) {
    final status = int.tryParse(error.statusCode ?? '');

    return status != null && status >= 500
        ? AppErrorCode.unexpected
        : AppErrorCode.network;
  }

  if (error is http.ClientException) {
    return AppErrorCode.network;
  }

  if (error is AuthException) {
    final status = int.tryParse(error.statusCode ?? '');

    if (status != null && status >= 500) {
      return AppErrorCode.unexpected;
    }

    if (status == 403) {
      return AppErrorCode.permission;
    }

    return AppErrorCode.authentication;
  }

  if (error is PostgrestException) {
    final code = error.code ?? '';

    // PGRST116 can indicate either zero rows or multiple rows.
    // Without knowing the query context, database is safer than notFound.
    if (code == '42501' || code.startsWith('28')) {
      return AppErrorCode.permission;
    }

    // SQLSTATE classes 22 and 23 are not necessarily user-input errors.
    if (code.startsWith('08')) {
      return AppErrorCode.network;
    }

    return AppErrorCode.database;
  }

  if (error is StorageException) {
    return _classifyHttpStatus(int.tryParse(error.statusCode ?? ''));
  }

  if (error is FunctionException) {
    if (error is FunctionsFetchException || error.status == 0) {
      return AppErrorCode.network;
    }

    return _classifyHttpStatus(error.status);
  }

  return AppErrorCode.unexpected;
}

AppErrorCode _classifyHttpStatus(int? status) {
  if (status == null) return AppErrorCode.unexpected;

  if (status == 408 || status == 504) {
    return AppErrorCode.timeout;
  }

  if (status == 401) {
    return AppErrorCode.authentication;
  }

  if (status == 403) {
    return AppErrorCode.permission;
  }

  if (status == 404) {
    return AppErrorCode.notFound;
  }

  if (status == 400 || status == 422) {
    return AppErrorCode.validation;
  }

  // A server response does not necessarily indicate a database failure.
  if (status >= 500) {
    return AppErrorCode.unexpected;
  }

  return AppErrorCode.unexpected;
}
