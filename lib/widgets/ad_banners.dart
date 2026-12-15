import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../services/ad.dart';

class _AdLabel extends StatelessWidget {
  const _AdLabel();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 7, bottom: 5),
      child: Text(
        'ADVERTISEMENT',
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontSize: 9,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.5,
          color: AppColors.mutedForeground,
        ),
      ),
    );
  }
}

/// Pressable with the "opacity 0.85 while pressed" feedback from the RN app.
class _PressableOpacity extends StatefulWidget {
  const _PressableOpacity({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_PressableOpacity> createState() => _PressableOpacityState();
}

class _PressableOpacityState extends State<_PressableOpacity> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: Opacity(opacity: _pressed ? 0.85 : 1, child: widget.child),
    );
  }
}

/// Top leaderboard-style ad.
class TopAdBanner extends StatelessWidget {
  const TopAdBanner({
    super.key,
    required this.ad,
    required this.onPress,
    required this.topInset,
  });

  final Ad? ad;
  final VoidCallback onPress;
  final double topInset;

  @override
  Widget build(BuildContext context) {
    final hasImage = ad?.imageUrl.isNotEmpty ?? false;
    return _PressableOpacity(
      onTap: onPress,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(top: topInset),
        decoration: const BoxDecoration(
          color: AppColors.adBackground,
          border: Border(bottom: BorderSide(color: AppColors.adBorder)),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _AdLabel(),
            if (hasImage)
              Image.network(
                ad!.imageUrl,
                width: double.infinity,
                height: 90,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _TopPlaceholder(),
              )
            else
              const _TopPlaceholder(),
          ],
        ),
      ),
    );
  }
}

class _TopPlaceholder extends StatelessWidget {
  const _TopPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.adBorder)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.campaign_outlined, size: 22, color: AppColors.primary),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              'Your Ad Here — contact us to advertise',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom card-style ad.
class BottomAdBanner extends StatelessWidget {
  const BottomAdBanner({
    super.key,
    required this.ad,
    required this.onPress,
    required this.bottomInset,
  });

  final Ad? ad;
  final VoidCallback onPress;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final hasImage = ad?.imageUrl.isNotEmpty ?? false;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 16),
      child: _PressableOpacity(
        onTap: onPress,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.adBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.adBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _AdLabel(),
              if (hasImage)
                Image.network(
                  ad!.imageUrl,
                  width: double.infinity,
                  height: 130,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _BottomPlaceholder(),
                )
              else
                const _BottomPlaceholder(),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomPlaceholder extends StatelessWidget {
  const _BottomPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.adBorder)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.campaign_outlined, size: 26, color: AppColors.primary),
          const SizedBox(height: 5),
          Text(
            'Your Advertisement Here',
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Add an ad via the API to display it here',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
