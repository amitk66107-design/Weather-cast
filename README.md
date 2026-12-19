# Mausam Android APK project

This Flutter project packages the supplied `mausam.html` in an Android WebView. It keeps the existing weather UI and Open-Meteo functionality while adding an Android shell and location permission handling.

## Build the APK using only an Android phone

1. Create a GitHub account (if needed) and create a **public or private** repository named `mausam-app`.
2. Upload all files and folders from this project ZIP to the repository root. Make sure `.github/workflows/build-apk.yml` is included. If the GitHub mobile upload screen hides `.github`, use the browser's Desktop site mode.
3. Open the repository's **Actions** tab and select **Build Mausam APK**.
4. Tap **Run workflow** (or push to `main` to start automatically).
5. When the run finishes, open it and download the `mausam-release-apk` artifact. Extract the ZIP to get `app-release.apk`.
6. Open the APK on your phone and allow installation from that source if Android asks.

## Notes
- Internet is required for live weather and city search.
- GPS requires granting the app location permission.
- Existing HTML local storage is retained by the WebView, but the first-ever offline launch cannot fetch live data.
- The weather warnings are forecast-based guidance, not official government alerts.
