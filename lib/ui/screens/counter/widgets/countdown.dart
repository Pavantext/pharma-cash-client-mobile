import 'dart:async';

import 'package:flutter/widgets.dart';

/// Rebuilds every second with the time left until [until]; calls [onDone]
/// once when it reaches zero.
class Countdown extends StatefulWidget {
  const Countdown({
    required this.until,
    required this.builder,
    super.key,
    this.onDone,
  });

  final DateTime until;
  final Widget Function(BuildContext context, Duration left) builder;
  final VoidCallback? onDone;

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  Timer? _timer;
  bool _done = false;

  Duration get _left {
    final Duration left = widget.until.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(Countdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.until != widget.until) {
      _done = false;
      _start();
    }
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    setState(() {});
    if (_left == Duration.zero) {
      _timer?.cancel();
      if (!_done) {
        _done = true;
        widget.onDone?.call();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _left);
}
