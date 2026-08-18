import 'package:flutter/material.dart';

class MovementButton extends StatelessWidget {
  final IconData icon;

  final String label;

  final bool enabled;

  final bool active;

  final VoidCallback onPress;

  final VoidCallback onRelease;

  const MovementButton({
    super.key,
    required this.icon,
    required this.label,
    required this.enabled,
    required this.active,
    required this.onPress,
    required this.onRelease,
  });

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,

      // ===============================================
      // DEDO ABAJO
      // ===============================================

      onPointerDown: (_) {
        if (enabled) {
          onPress();
        }
      },

      // ===============================================
      // DEDO ARRIBA
      // ===============================================

      onPointerUp: (_) {
        onRelease();
      },

      // ===============================================
      // ANDROID CANCELA EL GESTO
      // ===============================================

      onPointerCancel: (_) {
        onRelease();
      },

      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 100),
        width: 120,
        height: 100,
        decoration: BoxDecoration(
          color: active
              ? Colors.blue
              : enabled
                  ? Colors.white.withValues(
                      alpha: 0.08,
                    )
                  : Colors.white.withValues(
                      alpha: 0.025,
                    ),
          borderRadius:
              BorderRadius.circular(22),
          border: Border.all(
            width: active ? 2 : 1,
            color: active
                ? Colors.blueAccent
                : enabled
                    ? Colors.white.withValues(
                        alpha: 0.16,
                      )
                    : Colors.white.withValues(
                        alpha: 0.05,
                      ),
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.blue.withValues(
                      alpha: 0.35,
                    ),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 45,
              color: enabled
                  ? Colors.white
                  : Colors.white24,
            ),

            const SizedBox(height: 3),

            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: enabled
                    ? Colors.white
                    : Colors.white24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}