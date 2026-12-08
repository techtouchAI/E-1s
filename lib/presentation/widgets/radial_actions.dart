import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One action offered by the radial sheet menu.
class RadialAction {
  const RadialAction({required this.label, required this.icon, required this.onPressed});

  /// Tooltip and accessibility label of the action.
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
}

/// A round «+» button that fans its actions out along an arc above it.
///
/// The actions stay out of focus (and out of the tap area) while the menu is
/// closed, so the button never blocks the sheet underneath. Escape closes the
/// menu; every action closes it before running.
class RadialActions extends StatefulWidget {
  const RadialActions({
    super.key,
    required this.actions,
    this.heroTag = 'plan-sheet-radial-actions',
    this.expandLabel = 'Sheet options',
    this.collapseLabel = 'Close sheet options',
  });

  final List<RadialAction> actions;

  /// Hero tag of the button; pass null on screens that push routes from the
  /// same spot so the flight cannot hide the destination button.
  final Object? heroTag;

  final String expandLabel;
  final String collapseLabel;

  @override
  State<RadialActions> createState() => _RadialActionsState();
}

class _RadialActionsState extends State<RadialActions> {
  bool _open = false;
  final FocusNode _mainFocus = FocusNode(debugLabel: 'RadialActions');

  @override
  void dispose() {
    _mainFocus.dispose();
    super.dispose();
  }

  /// Spread of the arc above the button, in degrees (centred on "up").
  static const double _sweep = 150;
  static const double _buttonSize = 48;

  /// Minimum centre-to-centre distance between neighbouring actions.
  static const double _spacing = 60;
  static const double _minRadius = 78;

  /// Bottom offset of the action centres when collapsed (the FAB centre).
  static const double _baseline = 25;

  double get _radius {
    final count = widget.actions.length;
    if (count < 2) return _minRadius;
    final step = _sweep / (count - 1) * math.pi / 180;
    // Chord length between neighbours: 2r·sin(step/2) >= _spacing.
    return math.max(_minRadius, _spacing / (2 * math.sin(step / 2)));
  }

  /// Angle of action [index] in degrees: evenly spaced along the upper arc,
  /// starting at the left.
  double _angle(int index) {
    final count = widget.actions.length;
    const start = 270 - _sweep / 2;
    return count < 2 ? 270 : start + index * _sweep / (count - 1);
  }

  void _toggle() {
    setState(() => _open = !_open);
    _mainFocus.requestFocus();
  }

  void _run(RadialAction action) {
    setState(() => _open = false);
    _mainFocus.requestFocus();
    action.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final duration =
        MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 300);
    final radius = _radius;
    final width = 2 * radius + _buttonSize + 16;
    final height = radius + _buttonSize + _baseline + 24;
    final centerLeft = width / 2 - _buttonSize / 2;
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          DismissIntent: CallbackAction<DismissIntent>(onInvoke: (_) {
            if (_open) setState(() => _open = false);
            _mainFocus.requestFocus();
            return null;
          }),
        },
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: <Widget>[
              for (var i = 0; i < widget.actions.length; i++)
                AnimatedPositioned(
                  duration: duration,
                  curve: Curves.easeOutBack,
                  bottom: _open
                      ? _baseline - math.sin(_angle(i) * math.pi / 180) * radius
                      : _baseline,
                  left: _open ? centerLeft + math.cos(_angle(i) * math.pi / 180) * radius : centerLeft,
                  child: ExcludeFocus(
                    excluding: !_open,
                    child: IgnorePointer(
                      ignoring: !_open,
                      child: AnimatedOpacity(
                        duration: duration,
                        opacity: _open ? 1 : 0,
                        child: Material(
                          elevation: 4,
                          shape: const CircleBorder(),
                          color: Theme.of(context).colorScheme.surface,
                          child: IconButton(
                            constraints: const BoxConstraints.tightFor(
                              width: _buttonSize,
                              height: _buttonSize,
                            ),
                            tooltip: widget.actions[i].label,
                            icon: Icon(widget.actions[i].icon),
                            onPressed:
                                widget.actions[i].onPressed == null ? null : () => _run(widget.actions[i]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: FloatingActionButton(
                  focusNode: _mainFocus,
                  heroTag: widget.heroTag,
                  tooltip: _open ? widget.collapseLabel : widget.expandLabel,
                  onPressed: _toggle,
                  child: AnimatedRotation(
                    turns: _open ? 0.125 : 0,
                    duration: duration,
                    child: const Icon(Icons.add),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
