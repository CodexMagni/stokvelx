#!/usr/bin/env bash
# Generates the android/ and ios/ folders (this repo ships lib/, test/ and
# assets/ only) and applies the native settings StokvelX needs.
# Run once from the project root:  bash tool/setup_platforms.sh
set -euo pipefail

flutter create . --org za.co.stokvelx --project-name stokvelx --platforms android,ios

# --- Android ---------------------------------------------------------------
MANIFEST=android/app/src/main/AndroidManifest.xml
if ! grep -q "USE_BIOMETRIC" "$MANIFEST"; then
  # INTERNET is only added to debug builds by default; release needs it too.
  sed -i.bak 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <uses-permission android:name="android.permission.USE_BIOMETRIC"/>\n    <application#' "$MANIFEST"
  rm -f "$MANIFEST.bak"
fi

# local_auth needs a FragmentActivity on Android.
MAIN=$(find android/app/src/main -name 'MainActivity.kt' | head -n1)
if [ -n "$MAIN" ] && ! grep -q FlutterFragmentActivity "$MAIN"; then
  sed -i.bak 's/import io.flutter.embedding.android.FlutterActivity/import io.flutter.embedding.android.FlutterFragmentActivity/; s/: FlutterActivity()/: FlutterFragmentActivity()/' "$MAIN"
  rm -f "$MAIN.bak"
fi

# --- iOS -------------------------------------------------------------------
PLIST=ios/Runner/Info.plist
if ! grep -q NSFaceIDUsageDescription "$PLIST"; then
  # Insert before the last </dict>.
  awk 'BEGIN{n=0} {lines[++n]=$0} END{last=0; for(i=n;i>0;i--) if (lines[i] ~ /<\/dict>/) {last=i; break}
       for(i=1;i<=n;i++){ if(i==last){ print "\t<key>NSFaceIDUsageDescription</key>"; print "\t<string>StokvelX uses Face ID as an extra check before opening your stokvel.</string>" } print lines[i] } }' "$PLIST" > "$PLIST.tmp"
  mv "$PLIST.tmp" "$PLIST"
fi

# image_picker (profile photo): camera and photo library usage text.
if ! grep -q NSCameraUsageDescription "$PLIST"; then
  awk 'BEGIN{n=0} {lines[++n]=$0} END{last=0; for(i=n;i>0;i--) if (lines[i] ~ /</dict>/) {last=i; break}
       for(i=1;i<=n;i++){ if(i==last){ print "	<key>NSCameraUsageDescription</key>"; print "	<string>StokvelX uses the camera only when you choose to take a profile photo.</string>"; print "	<key>NSPhotoLibraryUsageDescription</key>"; print "	<string>StokvelX opens your photos only when you choose a profile photo.</string>" } print lines[i] } }' "$PLIST" > "$PLIST.tmp"
  mv "$PLIST.tmp" "$PLIST"
fi

flutter pub get
echo "Done. Run: flutter run"
