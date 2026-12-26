#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
device="${1:-booted}"
scratch=$(mktemp -d)
trap 'rm -f "$scratch/MapChecks"; rmdir "$scratch"' EXIT
xcrun --sdk iphonesimulator swiftc -sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" \
  -target "$(uname -m)-apple-ios26.5-simulator" -default-isolation MainActor \
  Cartographer/Models/{Map,Place,Route,RoutePoint}Model.swift \
  Cartographer/App/AppTheme.swift Cartographer/Views/Map/CreateMapView.swift \
  Cartographer/Views/Annotation/PinEditor.swift Cartographer/Views/Export/MapArchive.swift \
  Cartographer/Services/{DirectionsService,GeocodingService,LibraryAlerts}.swift Tests/MapChecks.swift -o "$scratch/MapChecks"
xcrun simctl spawn "$device" "$scratch/MapChecks" "${@:2}"
