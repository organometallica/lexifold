# Android private playtest build

Alpha.9 uses Godot 4.7.2 stable standard (`ed1daf0bf`) and the matching Android debug template. The private APK is debug-signed, with package ID `org.organometallica.lexifold`, version code 9, minimum Android 7.0 (API 24) and target API 36. The physical-device APK contains only arm64-v8a. A separate x86_64 APK supports emulator testing. The Compatibility renderer, ETC2/ASTC import, and sensor-landscape orientation are enabled. The package does not request Internet access or broad shared-storage permission.

The verified Windows host used a project-local Microsoft OpenJDK 17.0.21.1 and Android command-line tools 22.0. The SDK contained Platforms 35 and 36, Build Tools 35.0.1 and 36.0.0, ADB 37.0.3, and Emulator 37.3.10. The stock Godot export uses Build Tools 36.0.0 for package verification. Google SDK licenses were accepted for this local installation. This build uses the prebuilt template. Gradle, NDK and CMake are unnecessary for it. Follow the official [Godot Android setup](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html) for provisioning.

## Reproduce the pair on Windows

Install the pinned engine and templates. Set Godot's Android SDK, Java SDK and debug keystore paths in Editor Settings. Preserve your existing debug keystore to make new builds installable as updates. Keep the key and the editor's local settings out of the repository. Run from the project root with the corresponding `JAVA_HOME` and editor data environment:

```powershell
python -B tools/build_closed_alpha.py --mobile-pair
python -B tools/build_android.py --sdk .local/m4a-toolchain/sdk
python -B tools/build_android.py --sdk .local/m4a-toolchain/sdk --emulator
```

This workstation uses `.local/m4a-toolchain/jdk`, `.local/m4a-toolchain/sdk` and `.local/godot-appdata/Godot`. Pass `--engine` if Godot's console executable is unavailable on PATH. Pass `--source` to use the preserved private Windows checkpoint. The script verifies its source digest, engine, APK identity, ABI, signature and bundled runtime resources before writing artifacts. It refuses to overwrite completed output directories. Build identity is reproducible from the checkpoint. Signing keys and archive timestamps can change binary hashes.

## Distribution

Give ARM64 playtesters the APK, `START_HERE.txt` and `LICENSES.txt`. Keep the private source ZIP local. The APK installs through Android's normal installation prompts. Reuse the same signing certificate for updates. For a development device you own or have permission to use, run `adb devices -l`, then `adb -s <serial> install -r <apk>`. The x86_64 APK is reserved for AVDs. Production signing and public store submission are deferred. See [verification results](ANDROID_VERIFICATION.md).

## Alpha.10 update

The same commands now default to alpha.10. Both Android variants keep package ID org.organometallica.lexifold and use code 10. Use the same local debug keystore used for alpha.9. Use adb install -r for a same-ABI development update, which keeps app data. A different architecture or signing identity must be handled separately. The original alpha.9 distributions remain preserved. To rebuild alpha.9, supply its private snapshot and pass --version 0.1.0-alpha.9 to the Android builder.

## Alpha.11 controller update

The current paired build commands produce alpha.11 with Android version code 11. The original package identifier and alpha.10 signing certificate are unchanged. The APK retains minimum API 24 and target API 36. The matching x86_64 emulator build updated over alpha.10 and resumed the existing run. Alpha.10 stays available separately.
