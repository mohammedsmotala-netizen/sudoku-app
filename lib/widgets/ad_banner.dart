import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  // ---------------------------------------------------------------
  // AD UNIT IDs — currently Google's shared TEST ids.
  // Before release, replace BOTH with your own banner ad unit ids
  // from the AdMob console (Apps > [your app] > Ad units).
  // Android and iOS each get their own id.
  // ---------------------------------------------------------------
  static const String androidBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111'; // TEST id
  static const String iosBannerAdUnitId =
      'ca-app-pub-3940256099942544/2934735716'; // TEST id

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  String get _adUnitId => defaultTargetPlatform == TargetPlatform.iOS
      ? AdBanner.iosBannerAdUnitId
      : AdBanner.androidBannerAdUnitId;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) return; // AdMob is not supported on Flutter web
    _bannerAd = BannerAd(
      adUnitId: _adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => setState(() => _isLoaded = true),
        onAdFailedToLoad: (ad, error) => ad.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      // AdMob can't serve ads on Flutter web, so during browser-based
      // development we show where the banner will sit on real phones.
      return Container(
        height: 50,
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: Text(
          'Ad banner appears here on phones (not shown in web preview)',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
      );
    }
    if (_bannerAd == null || !_isLoaded) return const SizedBox(height: 50);
    return SizedBox(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
