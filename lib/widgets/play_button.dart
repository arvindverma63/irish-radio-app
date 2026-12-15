import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../services/radio_player.dart';

/// Big round play/stop button with the pulsing ring behind it.
class PlayButton extends StatefulWidget {
  const PlayButton({super.key, required this.state, required this.onPressed});

  final PlayerState state;
  final VoidCallback onPressed;

  @override
  State<PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<PlayButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  );
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant PlayButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) _syncPulse();
  }

  void _syncPulse() {
    if (widget.state == PlayerState.playing) {
      _pulse.repeat();
    } else {
      // Ease back to rest (scale 1, opacity 0).
      _pulse.animateTo(0, duration: const Duration(milliseconds: 200));
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  // 0→0.5: grow to 1.55 / fade in to 0.4; 0.5→1: shrink back / fade out.
  double _tri(double t) => t < 0.5 ? t * 2 : (1 - t) * 2;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isLoading = state == PlayerState.loading;
    final isPlaying = state == PlayerState.playing;
    final isError = state == PlayerState.error;

    Widget icon;
    if (isLoading) {
      icon = const SizedBox(
        width: 36,
        height: 36,
        child: CircularProgressIndicator(
          color: AppColors.primaryForeground,
          strokeWidth: 3,
        ),
      );
    } else if (isPlaying) {
      icon = const Icon(Icons.stop_rounded, size: 52, color: AppColors.primaryForeground);
    } else if (isError) {
      icon = const Icon(Icons.refresh_rounded, size: 46, color: AppColors.primaryForeground);
    } else {
      icon = const Padding(
        padding: EdgeInsets.only(left: 4),
        child: Icon(Icons.play_arrow_rounded, size: 60, color: AppColors.primaryForeground),
      );
    }

    return SizedBox(
      width: 230, // room for the 148 * 1.55 ring
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, _) {
              final k = Curves.easeInOut.transform(_tri(_pulse.value));
              return Opacity(
                opacity: 0.4 * k,
                child: Transform.scale(
                  scale: 1 + 0.55 * k,
                  child: Container(
                    width: 148,
                    height: 148,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 2),
                    ),
                  ),
                ),
              );
            },
          ),
          Semantics(
            button: true,
            label: isPlaying ? 'Stop' : 'Play',
            child: GestureDetector(
              key: const Key('play-stop-button'),
              onTapDown: isLoading ? null : (_) => setState(() => _pressed = true),
              onTapUp: isLoading ? null : (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              onTap: isLoading ? null : widget.onPressed,
              child: AnimatedScale(
                scale: _pressed ? 0.94 : 1,
                duration: const Duration(milliseconds: 90),
                child: AnimatedOpacity(
                  opacity: _pressed ? 0.88 : 1,
                  duration: const Duration(milliseconds: 90),
                  child: Container(
                    width: 116,
                    height: 116,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isError ? AppColors.destructive : AppColors.primary,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2E7D32).withValues(alpha: 0.5),
                          offset: const Offset(0, 6),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: icon,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
