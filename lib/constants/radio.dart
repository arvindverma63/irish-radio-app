// ─── Stream Configuration ──────────────────────────────────────────────────────
// Update streamUrl with the exact audio stream URL from irishradio.org
const String streamUrl = 'https://securestreams4.autopo.st:1661/stream';

const String stationName = 'Irish Radio';
const String stationTagline = 'Live 24/7';

// ─── Ad feed (Vercel) ─────────────────────────────────────────────────────────
// URL of the static ads.json served by the `vercel-ads` project
// (github.com/arvindverma63/irish-radio-ads). The app reads ads straight from
// it, so updating ads.json on Vercel changes the ad without an app release.
// Override at build time:  --dart-define=ADS_URL=https://.../ads.json
const String adsUrl = String.fromEnvironment(
  'ADS_URL',
  defaultValue: 'https://irish-radio-ads.vercel.app/ads.json',
);

// ─── Backend API (optional: analytics) ──────────────────────────────────────────────────────────────
// Domain of the api-server (ads + analytics), without protocol.
// Pass at build time:  flutter run --dart-define=API_DOMAIN=your-domain.com
// (Equivalent of EXPO_PUBLIC_DOMAIN in the Expo app.)
const String apiDomain = String.fromEnvironment('API_DOMAIN');

/// Base URL for API calls. Empty domain → relative "/api" (works on web when
/// the app is served from the same origin as the API, like the Expo build).
String get apiBase => apiDomain.isNotEmpty ? 'https://$apiDomain/api' : '/api';

/// Analytics (installs, listens, impressions, clicks) need the API server, so
/// they are only sent when API_DOMAIN is configured.
bool get analyticsEnabled => apiDomain.isNotEmpty;

// ─── Advertisement Configuration (fallback) ──────────────────────────────────
const String adImageUrl = '';
const String adLinkUrl = 'https://www.irishradio.org';
const String adLabel = 'Your Advertisement Here';
