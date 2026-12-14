import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;

/// Allows a list that fits its first viewport to scroll past a floating action.
/// Long lists keep their usual footer because the action hides while scrolling.
class FirstViewportFabClearance extends StatefulWidget {
  const FirstViewportFabClearance({
    super.key,
    required this.controller,
    required this.itemCount,
    required this.builder,
    required this.actionVisible,
    required this.floatingActionBuilder,
    this.visibilityResetToken,
    this.listPadding = EdgeInsets.zero,
  });

  final ScrollController controller;
  final int itemCount;
  final Widget Function(BuildContext, EdgeInsets, GlobalKey) builder;
  final bool actionVisible;
  final Widget Function(bool visible)? floatingActionBuilder;
  final Object? visibilityResetToken;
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
  bool _clearanceEligible = false;
  bool _pinAction = false;
  bool _suppressAction = false;

  bool get _actionIsVisible =>
      !_suppressAction && (_pinAction || widget.actionVisible);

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
        oldWidget.visibilityResetToken != widget.visibilityResetToken ||
        widget.floatingActionBuilder == null) {
      _extraBottom = 0;
      _clearanceEligible = false;
      _pinAction = false;
      _suppressAction = false;
    }
    _scheduleCheck();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_scheduleCheck);
    super.dispose();
  }

  void _setClearance(double value, {required bool eligible}) {
    if ((_extraBottom - value).abs() < .1 &&
        _clearanceEligible == eligible &&
        (eligible || (!_pinAction && !_suppressAction))) {
      return;
    }
    setState(() {
      _extraBottom = value;
      _clearanceEligible = eligible;
      if (!eligible) {
        _pinAction = false;
        _suppressAction = false;
      }
    });
  }

  bool _onUserScroll(UserScrollNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical ||
        !_clearanceEligible ||
        widget.floatingActionBuilder == null) {
      return false;
    }
    if (notification.direction == ScrollDirection.reverse) {
      // Scrolling into the action's row should keep it visible. This also
      // restores it after a previous upward gesture hid it on a short list.
      if (!_pinAction || _suppressAction) {
        setState(() {
          _pinAction = true;
          _suppressAction = false;
        });
        _scheduleCheck();
      }
    } else if (notification.direction == ScrollDirection.forward &&
        (_pinAction || widget.controller.offset > .01)) {
      // Removing the footer may clamp a short list back to offset zero. Keep
      // the action hidden through that correction instead of revealing it.
      setState(() {
        _pinAction = false;
        _suppressAction = true;
        _extraBottom = 0;
      });
      _scheduleCheck();
    }
    return false;
  }

  void _scheduleCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (!mounted || !widget.controller.hasClients) return;
      if (widget.floatingActionBuilder == null || widget.itemCount == 0) {
        _setClearance(0, eligible: false);
        return;
      }
      final position = widget.controller.position;
      final baseExtent = math.max(0.0, position.maxScrollExtent - _extraBottom);
      if (baseExtent > .1) {
        _setClearance(0, eligible: false);
        return;
      }
      final viewport = context.findRenderObject();
      final lastBox = _lastItemKey.currentContext?.findRenderObject();
      final actionBox = _actionKey.currentContext?.findRenderObject();
      if (viewport is! RenderBox || lastBox is! RenderBox) return;
      if (actionBox is RenderBox && actionBox.size.height > .1) {
        // Retain the full button size for eligibility checks while its hiding
        // animation shrinks it. Hidden actions themselves receive no footer.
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
      final eligible = itemRect.overlaps(actionRect);
      _setClearance(
        eligible && _actionIsVisible
            ? math.max(
                0.0,
                viewport.size.height -
                    actionRect.top +
                    _margin -
                    widget.listPadding.bottom,
              )
            : 0,
        eligible: eligible,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    _scheduleCheck();
    final floatingAction = widget.floatingActionBuilder?.call(_actionIsVisible);
    final behavior = ScrollConfiguration.of(context);
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        _scheduleCheck();
        return false;
      },
      child: NotificationListener<UserScrollNotification>(
        onNotification: _onUserScroll,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ScrollConfiguration(
              behavior: _clearanceEligible
                  ? behavior.copyWith(
                      physics: AlwaysScrollableScrollPhysics(
                        parent: behavior.getScrollPhysics(context),
                      ),
                    )
                  : behavior,
              child: widget.builder(
                context,
                widget.listPadding.copyWith(
                  bottom: widget.listPadding.bottom + _extraBottom,
                ),
                _lastItemKey,
              ),
            ),
            if (floatingAction != null)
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
                    child: floatingAction,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
