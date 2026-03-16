#!/bin/bash
# Script to generate Firebase configuration files for different environments/flavors
# Feel free to reuse and adapt this script for your own projects

if [[ $# -eq 0 ]]; then
  echo "Error: No environment specified. Use 'dev', 'uat', or 'prod'."
  exit 1
fi

case $1 in
  dev)
    flutterfire config \
      --project=morning-news-dev-39062 \
      --out=lib/firebase_options_dev.dart \
      --ios-bundle-id=com.example.morningNews.dev \
      --ios-out=ios/flavors/dev/GoogleService-Info.plist \
      --android-package-name=com.example.morning_news_dev \
      --android-out=android/app/src/dev/google-services.json
    ;;
  uat)
    flutterfire config \
      --project=morning-news-uat \
      --out=lib/firebase_options_uat.dart \
      --ios-bundle-id=com.example.morningNews.uat \
      --ios-out=ios/flavors/uat/GoogleService-Info.plist \
      --android-package-name=com.example.morning_news_uat \
      --android-out=android/app/src/uat/google-services.json
    ;;
  prod)
    flutterfire config \
      --project=morning-news-1e6b1 \
      --out=lib/firebase_options_prod.dart \
      --ios-bundle-id=com.example.morningNews \
      --ios-out=ios/flavors/prod/GoogleService-Info.plist \
      --android-package-name=com.example.morning_news \
      --android-out=android/app/src/prod/google-services.json
    ;;
  *)
    echo "Error: Invalid environment specified. Use 'dev', 'uat', or 'prod'."
    exit 1
    ;;
esac