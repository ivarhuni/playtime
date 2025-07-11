# Google Maps API Key Setup

This guide walks you through setting up Google Maps API keys securely for both Android and iOS platforms.

## 1. Get Your Google Maps API Key

1. Go to the [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the following APIs:
   - **Maps SDK for Android**
   - **Maps SDK for iOS** (if planning iOS support)
4. Go to "Credentials" → "Create Credentials" → "API Key"
5. Copy your API key
6. **Important**: Restrict your API key:
   - For Android: Add your app's package name (`is.play.playground`) and SHA-1 fingerprint
   - For iOS: Add your app's bundle identifier

## 2. Configure Android

### Add API Key to local.properties
1. Open `android/local.properties`
2. Replace `YOUR_GOOGLE_MAPS_API_KEY_HERE` with your actual API key:
   ```
   GOOGLE_MAPS_API_KEY=AIzaSyBxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
   ```

### Get SHA-1 Fingerprint (for API key restriction)
Run this command in the project root:
```bash
cd android && ./gradlew signingReport
```
Copy the SHA-1 fingerprint from the debug keystore and add it to your API key restrictions in Google Cloud Console.

## 3. Configure iOS (Future)

### Add API Key to Config.plist
1. Open `ios/Runner/Config.plist`
2. Replace `YOUR_GOOGLE_MAPS_API_KEY_HERE` with your actual API key:
   ```xml
   <key>GOOGLE_MAPS_API_KEY</key>
   <string>AIzaSyBxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx</string>
   ```

## 4. Security Notes

- **Never commit API keys to version control**
- The `local.properties` and `Config.plist` files are already in `.gitignore`
- Use API key restrictions in Google Cloud Console
- Monitor your API usage and set up billing alerts

## 5. Testing

After setting up your API key:
1. Run `flutter clean`
2. Run `flutter pub get`
3. Run your app on an Android device or emulator
4. Navigate to a location detail screen to see the map

## 6. Troubleshooting

### Common Issues:
- **Gray map with "For development purposes only"**: API key not properly configured
- **Map not showing**: Check API key restrictions and ensure Maps SDK for Android is enabled
- **"This app is not authorized"**: SHA-1 fingerprint not added to API key restrictions

### Debug Steps:
1. Check `android/local.properties` has correct API key
2. Verify API key restrictions in Google Cloud Console
3. Ensure Maps SDK for Android is enabled
4. Check logcat for detailed error messages: `flutter logs`

## 7. Production Considerations

Before releasing to production:
1. Create a separate API key for production
2. Set up proper API key restrictions
3. Enable billing and set up usage alerts
4. Consider using ProGuard to obfuscate your release builds 