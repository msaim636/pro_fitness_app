import 'dart:io';

void main() async {
  final androidManifestFile = File('android/app/src/main/AndroidManifest.xml');
  var androidManifest = await androidManifestFile.readAsString();
  if (!androidManifest.contains('android.permission.CAMERA')) {
    androidManifest = androidManifest.replaceFirst(
      '<manifest xmlns:android="http://schemas.android.com/apk/res/android">',
      '<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n    <uses-permission android:name="android.permission.CAMERA" />'
    );
    await androidManifestFile.writeAsString(androidManifest);
  }

  final iosPlistFile = File('ios/Runner/Info.plist');
  if (iosPlistFile.existsSync()) {
    var iosPlist = await iosPlistFile.readAsString();
    if (!iosPlist.contains('NSCameraUsageDescription')) {
      iosPlist = iosPlist.replaceFirst(
        '<dict>',
        '<dict>\n\t<key>NSCameraUsageDescription</key>\n\t<string>This app needs camera access to scan QR codes</string>'
      );
      await iosPlistFile.writeAsString(iosPlist);
    }
  }
}
