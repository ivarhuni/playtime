# Google Maps Setup Guide

This guide explains how to set up Google Maps for the location detail feature in the Love Assistant app.

## 🔑 Getting a Google Maps API Key

1. **Go to Google Cloud Console**
   - Visit [Google Cloud Console](https://console.cloud.google.com/)
   - Create a new project or select an existing one

2. **Enable Google Maps SDK**
   - Navigate to "APIs & Services" > "Library"
   - Search for "Maps SDK for Android"
   - Click "Enable"

3. **Create API Key**
   - Go to "APIs & Services" > "Credentials"
   - Click "Create Credentials" > "API Key"
   - Copy the generated API key

4. **Restrict API Key (Recommended)**
   - Click on your API key to edit it
   - Under "Application restrictions", select "Android apps"
   - Add your app's package name: `is.snjohus.love_assistant`
   - Under "API restrictions", select "Maps SDK for Android"

## 📱 Android Configuration

### 1. Add API Key to Android Manifest

Replace `YOUR_GOOGLE_MAPS_API_KEY_HERE` in `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data 
    android:name="com.google.android.geo.API_KEY"
    android:value="AIza...your-actual-api-key-here"/>
```

### 2. Permissions Already Configured ✅

The following permissions are already added to `AndroidManifest.xml`:
- `ACCESS_FINE_LOCATION` - For precise user location
- `ACCESS_COARSE_LOCATION` - For approximate user location  
- `INTERNET` - For map tiles and geocoding

### 3. Package Dependencies Already Added ✅

The following packages are already in `pubspec.yaml`:
- `google_maps_flutter` - Google Maps integration
- `geolocator` - Location services
- `url_launcher` - Opening maps apps

## 🍎 iOS Configuration (TODO)

iOS support is planned for future implementation. The current focus is on Android.

Required for iOS:
- Add API key to `ios/Runner/AppDelegate.swift`
- Configure location permissions in `Info.plist`
- Enable Maps SDK for iOS in Google Cloud Console

## 🧪 Testing the Setup

1. **Add your API key** to AndroidManifest.xml
2. **Run the app** on an Android device/emulator
3. **Navigate to any location** from the location list
4. **Grant location permission** when prompted
5. **Verify map loads** correctly
6. **Test "Open in Maps"** button functionality

## 🔧 Troubleshooting

### Map doesn't load
- Verify API key is correct and not restricted too heavily
- Check that Maps SDK for Android is enabled
- Ensure device has internet connection

### Location permission issues
- Check that location services are enabled on device
- Verify app has location permissions in device settings

### "Open in Maps" doesn't work
- Ensure Google Maps or another maps app is installed
- Test with different map applications

## 💰 Pricing

Google Maps has a free tier with generous limits:
- 25,000 map loads per month free
- $2-7 per 1000 additional requests

For a playground app, this should be sufficient for development and moderate usage.

## 🔒 Security Best Practices

1. **Restrict your API key** to only your app's package
2. **Don't commit API keys** to version control
3. **Use different keys** for development/production
4. **Monitor usage** in Google Cloud Console
5. **Set up billing alerts** to avoid unexpected charges 