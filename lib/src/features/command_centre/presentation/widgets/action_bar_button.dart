import 'package:flutter/material.dart';

// ─── Shared design tokens ─────────────────────────────────────────────────────
const _kBlue     = Color(0xFF1565C0);
const _kRed      = Color(0xFFD32F2F);
const _kIcon     = Color(0xFF616161);
const _kDisabled = Color(0xFFBDBDBD);

/// Reusable base widget for every button in the [LeftActionBar].
///
/// Provides:
/// - Icon + label column layout (height ~64dp)
/// - Scale-down press animation (0.90)
/// - Ripple effect via [InkWell]
/// - Active/inactive/disabled/danger colour states
/// - Optional green dot for "active table" indicator
class ActionBarButton extends StatefulWidget {
  /// The icon to display.
  final IconData icon;

  /// Short label below the icon (Outfit 10sp).
  final String label;

  /// Whether the button responds to taps. Defaults to `true`.
  final bool enabled;

  /// Turns the icon blue (active state). Defaults to `false`.
  final bool isActive;

  /// Renders a small green dot in the top-right of the icon area.
  final bool activeDot;

  /// Turns the icon red (destructive action). Overrides [isActive].
  final bool dangerColor;

  /// Callback invoked on tap. If `null`, tap is ignored.
  final VoidCallback? onTap;

  const ActionBarButton({
    super.key,
    required this.icon,
    required this.label,
    this.enabled     = true,
    this.isActive    = false,
    this.activeDot   = false,
    this.dangerColor = false,
    this.onTap,
  });

  @override
  State<ActionBarButton> createState() => _ActionBarButtonState();
}

class _ActionBarButtonState extends State<ActionBarButton> {
  bool _pressed = false;

  Color get _iconColor {
    if (!widget.enabled) return _kDisabled;
    if (widget.dangerColor) return _kRed;
    if (widget.isActive) return _kBlue;
    return _kIcon;
  }

  Color get _labelColor => widget.enabled ? _kIcon : _kDisabled;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.label,
      preferBelow: false,
      child: GestureDetector(
        onTapDown:   widget.enabled ? (_) => setState(() => _pressed = true)  : null,
        onTapUp:     widget.enabled ? (_) { setState(() => _pressed = false); widget.onTap?.call(); } : null,
        onTapCancel: widget.enabled ? ()  => setState(() => _pressed = false) : null,
        child: AnimatedScale(
          scale: _pressed ? 0.90 : 1.0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: SizedBox(
            width: 80,
            height: 64,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.enabled ? widget.onTap : null,
                splashColor: _kBlue.withValues(alpha: 0.12),
                highlightColor: _kBlue.withValues(alpha: 0.06),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(widget.icon, color: _iconColor, size: 24),
                        const SizedBox(height: 4),
                        Text(
                          widget.label,
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                            color: _labelColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    // Green active-table dot
                    if (widget.activeDot)
                      Positioned(
                        top: 10, right: 16,
                        child: Container(
                          width: 8, height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF4CAF50),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
