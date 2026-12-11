import 'dart:isolate';

/// Runs [work] on [input] in a background isolate.
///
/// Always go through this instead of calling `Isolate.run` with a closure
/// written inside a method. Dart sends a closure's whole captured scope to
/// the isolate, so a closure that sits next to anything holding a
/// `BuildContext`, `NavigatorState` or `Ref` fails with "Illegal argument in
/// isolate message". Here the closure only ever sees [work] and [input].
Future<R> runInBackground<I, R>(R Function(I input) work, I input) =>
    Isolate.run(() => work(input));
