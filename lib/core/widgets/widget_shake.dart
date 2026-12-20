import 'dart:async';

import 'package:material_ui/material_ui.dart';

class StaggeredEntry extends StatefulWidget {
  final int index;
  final Widget child;
  final Duration duration;

  const StaggeredEntry({
    super.key,
    required this.index,
    required this.child,
    this.duration = const Duration(milliseconds: 240),
  });

  @override
  State<StaggeredEntry> createState() => _StaggeredEntryState();
}

class _StaggeredEntryState extends State<StaggeredEntry> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    final delayMs = widget.index.clamp(0, 6) * 32;
    if (delayMs == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _visible = true);
      });
    } else {
      _timer = Timer(Duration(milliseconds: delayMs), () {
        if (mounted) setState(() => _visible = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.05),
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}