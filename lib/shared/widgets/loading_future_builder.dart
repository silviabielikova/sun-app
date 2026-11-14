import 'package:flutter/material.dart';

class LoadingFutureBuilder<T> extends StatelessWidget {
  const LoadingFutureBuilder({
    super.key,
    required this.future,
    required this.builder,
    this.loading,
  });

  final Future<T>? future;
  final Widget Function(BuildContext context, T data) builder;

  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return loading ??
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
        }

        if (snapshot.hasError) {
          return const SizedBox.shrink();
        }

        return builder(context, snapshot.data as T);
      },
    );
  }
}
