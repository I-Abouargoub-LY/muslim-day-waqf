#!/usr/bin/env bash
set -euo pipefail

# Waqf Zero-Ads & Zero-Monetization CI Gate
# Fails the build if any ad, tracking, or commercial billing SDK is detected.

FORBIDDEN_REGEX='(admob|google_mobile_ads|applovin|mbridge|ironsource|unity_ads|facebook_audience|ads-adservices|in_app_purchase|play_billing|adjust_sdk|appsflyer)'

echo "[Waqf Guard] Scanning pubspec.yaml and platform manifests..."
if grep -rEi "$FORBIDDEN_REGEX" pubspec.yaml android/ ios/ 2>/dev/null; then
  echo "[FAIL] Forbidden ad/tracking/billing dependency detected! Waqf charter prohibits ads and commercial resale."
  exit 1
fi

echo "[PASS] Zero ads, zero trackers, zero monetization SDKs verified."
