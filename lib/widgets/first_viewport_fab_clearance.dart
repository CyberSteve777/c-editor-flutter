import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Allows a list that fits its first viewport to scroll past a floating action.
/// Long lists keep their usual footer because the action hides while scrolling.
class FirstViewportFabClearance extends StatefulWidget {
  const FirstViewportFabClearance({
    super.key,
    required this.controller,
    required this.itemCount,
    required this.builder,
    required this.floatingAction,
    this.listPadding = EdgeInsets.zero,
  });

  final ScrollController controller;
  final int itemCount;
  final Widget Function(BuildContext, EdgeInsets, GlobalKey) builder;
  final Widget? floatingAction;
  final EdgeInsets listPadding;

  @override
  State<FirstViewportFabClearance> createState() =>
      _FirstViewportFabClearanceState();
}

class _FirstViewportFabClearanceState extends State<FirstViewportFabClearance> {
  static const _margin = 16.0;
  final _lastItemKey = GlobalKey();
  final _actionKey = GlobalKey();
  Size? _actionSize;
  double _extraBottom = 0;
  bool _checkScheduled = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_scheduleCheck);
  }

  @override
  void didUpdateWidget(covariant FirstViewportFabClearance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_scheduleCheck);
      widget.controller.addListener(_scheduleCheck);
    }
    if (oldWidget.itemCount != widget.itemCount ||
        widget.floatingAction == null) {
      _extraBottom = 0;
    }
    _scheduleCheck();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_scheduleCheck);
    super.dispose();
  }

  void _setClearance(double value) {
    if ((_extraBottom - value).abs() < .1) return;
    setState(() => _extraBottom = value);
  }

  void _scheduleCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (!mounted || !widget.controller.hasClients) return;
      if (widget.floatingAction == null || widget.itemCount == 0) {
        _setClearance(0);
        return;
      }
      final position = widget.controller.position;
      final baseExtent = math.max(0.0, position.maxScrollExtent - _extraBottom);
      if (baseExtent > .1) {
        _setClearance(0);
        return;
      }
      final viewport = context.findRenderObject();
      final lastBox = _lastItemKey.currentContext?.findRenderObject();
      final actionBox = _actionKey.currentContext?.findRenderObject();
      if (viewport is! RenderBox || lastBox is! RenderBox) return;
      if (actionBox is RenderBox && actionBox.size.height > .1) {
        // A shrinking SizeTransition must not remove the extra scroll range and
        // clamp the list back to its top, which would reveal the button again.
        _actionSize = Size(
          actionBox.size.width,
          math.max(_actionSize?.height ?? 0, actionBox.size.height),
        );
      }
      final actionSize = _actionSize;
      if (actionSize == null) return;
      final actionRect = Rect.fromLTWH(
        viewport.size.width - _margin - actionSize.width,
        viewport.size.height - _margin - actionSize.height,
        actionSize.width,
        actionSize.height,
      );
      final itemRect =
          (lastBox.localToGlobal(Offset.zero, ancestor: viewport) &
                  lastBox.size)
              .translate(0, position.pixels);
      _setClearance(
        itemRect.overlaps(actionRect)
            ? math.max(
                0.0,
                viewport.size.height -
                    actionRect.top +
                    _margin -
                    widget.listPadding.bottom,
              )
            : 0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    _scheduleCheck();
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        _scheduleCheck();
        return false;
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.builder(
            context,
            widget.listPadding.copyWith(
              bottom: widget.listPadding.bottom + _extraBottom,
            ),
            _lastItemKey,
          ),
          if (widget.floatingAction != null)
            Positioned(
              right: _margin,
              bottom: _margin,
              child: NotificationListener<SizeChangedLayoutNotification>(
                onNotification: (_) {
                  _scheduleCheck();
                  return false;
                },
                child: SizeChangedLayoutNotifier(
                  key: _actionKey,
                  child: widget.floatingAction!,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
