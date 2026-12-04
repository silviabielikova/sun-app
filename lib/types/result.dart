import 'package:flutter/foundation.dart';

sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok._;

  const factory Result.error(Exception error) = Error._;

  T? logAndGetOrNull(String label) => switch (this) {
    Ok(:final value) => value,
    Error(:final error) => () {
      debugPrint('$label: $error');
      return null;
    }(),
  };
}

final class Ok<T> extends Result<T> {
  const Ok._(this.value);

  final T value;
}

final class Error<T> extends Result<T> {
  const Error._(this.error);

  final Exception error;
}
