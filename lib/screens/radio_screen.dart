import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_colors.dart';
import '../constants/radio.dart';
import '../services/ad_service.dart';
import '../services/device_id_service.dart';
import '../services/radio_player.dart';
import '../widgets/ad_banners.dart';
import '../widgets/equalizer_bars.dart';
import '../widgets/play_button.dart';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key, required this.player});

  final RadioPlayer player;

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  final _deviceIdService = DeviceIdService();
  final _adService = AdService();
  bool _hasTrackedListen = false;

  RadioPlayer get _player => widget.player;

  @override
  void initState() {
    super.initState();
    _player.addListener(_onPlayerChanged);
    _adService.addListener(_onChanged);
    _init();
  }

  Future<void> _init() async {
    final id = await _deviceIdService.init();
    _adService.deviceId = id;
    _adService.start();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _onPlayerChanged() {
    final s = _player.state;
    // Track a listen event each time playback starts.
    if (s == PlayerState.playing && !_hasTrackedListen) {
      _hasTrackedListen = true;
      _adService.trackListen();
    }
    if (s == PlayerState.stopped || s == PlayerState.error) {
      // Reset so the next play session fires another event.
      _hasTrackedListen = false;
    }
    _onChanged();
  }

  @override
  void dispose() {
    _player.removeListener(_onPlayerChanged);
    _adService.removeListener(_onChanged);
    _adService.dispose();
    super.dispose();
  }

  void _handlePress() {
    HapticFeedback.mediumImpact();
    if (_player.state == PlayerState.playing) {
      _player.stop();
    } else {
      _player.play();
    }
  }

  void _handleAdPress() {
    final ad = _adService.ad;
    if (ad == null) return;
    _adService.trackClick(ad.id);
    if (ad.linkUrl.isNotEmpty) {
      launchUrl(Uri.parse(ad.linkUrl), mode: LaunchMode.externalApplication);
    }
  }

  static const _statusLabel = {
    PlayerState.stopped: 'Tap to listen live',
    PlayerState.loading: 'Connecting…',
    PlayerState.playing: 'LIVE',
    PlayerState.error: 'Connection failed — tap to retry',
  };

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final topInset = kIsWeb ? 67.0 : padding.top;
    final bottomInset = kIsWeb ? 34.0 : padding.bottom;

    final state = _player.state;
    final isPlaying = state == PlayerState.playing;
    final isError = state == PlayerState.error;
    final ad = _adService.ad;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ── Top Ad Banner ──
          TopAdBanner(ad: ad, onPress: _handleAdPress, topInset: topInset),

          // ── Station Header ──
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 8),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  margin: const EdgeInsets.only(bottom: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent, width: 2),
                  ),
                  child: const Text('☘', style: TextStyle(fontSize: 34, color: Color(0xFF4CAF50))),
                ),
                Text(
                  stationName,
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stationTagline.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    letterSpacing: 2.5,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),

          // ── Player ──
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // The button widget is 230px (room for the 1.55x pulse ring);
                // lay it out in 156px so spacing matches the original.
                SizedBox(
                  height: 156,
                  child: OverflowBox(
                    maxHeight: 230,
                    child: PlayButton(state: state, onPressed: _handlePress),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isPlaying) ...[
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      _statusLabel[state]!,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: isPlaying ? FontWeight.w700 : FontWeight.w400,
                        letterSpacing: isPlaying ? 3 : 0.3,
                        color: isError
                            ? AppColors.destructive
                            : isPlaying
                                ? AppColors.accent
                                : AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
                if (isPlaying) ...[
                  const SizedBox(height: 20),
                  const EqualizerBars(color: AppColors.primary),
                ],
              ],
            ),
          ),

          // ── Bottom Ad Banner ──
          BottomAdBanner(ad: ad, onPress: _handleAdPress, bottomInset: bottomInset),
        ],
      ),
    );
  }
}
