// AdMob service placeholder
// NOTE: Requires proper AdMob app ID and ad unit IDs to function.
// For development, this service acts as a no-op.
// To enable ads, replace the test IDs with your real AdMob IDs.

import 'package:flutter/foundation.dart';

/// Service for managing AdMob ads (interstitial and rewarded).
class AdService {
  bool _initialized = false;
  int _gameOverCount = 0;
  static const int _adFrequency = 3; // Show interstitial every N game overs

  /// Initialize AdMob SDK
  Future<void> init() async {
    // In production, initialize MobileAds here:
    // await MobileAds.instance.initialize();
    _initialized = true;
    debugPrint('AdService: initialized (placeholder mode)');
  }

  /// Record a game over and potentially show an interstitial ad
  Future<bool> onGameOver() async {
    _gameOverCount++;
    if (_gameOverCount >= _adFrequency) {
      _gameOverCount = 0;
      return await _showInterstitial();
    }
    return false;
  }

  /// Show an interstitial ad
  Future<bool> _showInterstitial() async {
    if (!_initialized) return false;
    debugPrint('AdService: would show interstitial ad');
    // In production, load and show interstitial here
    return false;
  }

  /// Show a rewarded video ad. Returns true if the user watched the full ad.
  Future<bool> showRewardedAd() async {
    if (!_initialized) return false;
    debugPrint('AdService: would show rewarded ad');
    // In production, load and show rewarded ad here
    // For now, always grant the reward (development mode)
    return true;
  }

  /// Check if rewarded ads are available
  bool get isRewardedAdAvailable => _initialized;

  void dispose() {
    // Clean up ad resources
  }
}
