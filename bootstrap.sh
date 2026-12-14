#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
flutter create --platforms=android,ios --org com.munzir --project-name munzir_html_app_studio .
flutter pub get
