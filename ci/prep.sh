#!/bin/bash
# Runs in the cloud build before "flutter pub get". Safe to run many times.

# 1) Same signing key every build, so new APKs install over the old app
if [ -f ci/debug.keystore ]; then
  mkdir -p ~/.android
  cp ci/debug.keystore ~/.android/debug.keystore
fi

# 2) Android permissions
M=android/app/src/main/AndroidManifest.xml
rm -f /tmp/perms.txt
for P in INTERNET RECORD_AUDIO CAMERA MODIFY_AUDIO_SETTINGS ACCESS_NETWORK_STATE BLUETOOTH_CONNECT VIBRATE POST_NOTIFICATIONS USE_FULL_SCREEN_INTENT WAKE_LOCK; do
  grep -q "permission.$P\"" $M || echo "    <uses-permission android:name=\"android.permission.$P\"/>" >> /tmp/perms.txt
done
if [ -f /tmp/perms.txt ]; then sed -i '/<manifest /r /tmp/perms.txt' $M; fi

# Show the incoming call screen over the lock screen and wake the phone
grep -q showWhenLocked $M || sed -i 's/<activity/& android:showWhenLocked="true" android:turnScreenOn="true"/' $M

# 3) Gradle: R8 off (Agora), desugaring (notifications plugin)
G=android/app/build.gradle
grep -q minifyEnabled $G || sed -i -e '/signingConfig.*signingConfigs.debug/a shrinkResources false' -e '/signingConfig.*signingConfigs.debug/a minifyEnabled false' $G
grep -q coreLibraryDesugaringEnabled $G || sed -i '/compileOptions {/a coreLibraryDesugaringEnabled true' $G
grep -q desugar_jdk_libs $G || printf "\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:1.2.2'\n}\n" >> $G

echo "---- manifest"; head -30 $M
echo "---- gradle"; grep -n -B2 -A3 "compileOptions\|desugar\|minifyEnabled" $G
