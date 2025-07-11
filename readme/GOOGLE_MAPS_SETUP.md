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
   - Add your app's package name: `is.play.playground`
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

## 🧪 Testing the Setup

1. **Add your API key** to AndroidManifest.xml
2. **Run the app** on an Android device/emulator
3. **Navigate to any location** from the location list
4. **Grant location permission** when prompted
5. **Verify map loads** correctly
6. **Test "Open in Maps"** button functionality
7. **Test dragging** the drawer to the top to cover the entire map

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

## ✨ Features Implemented

- **Interactive Google Maps** with custom markers
- **Draggable bottom drawer** (60% initial, 100% max coverage)
- **User location tracking** with distance calculation
- **"Open in Maps"** native app integration
- **Permission handling** with retry functionality
- **Loading states** with shimmer animations
- **Error handling** for map and location failures
- **Additional info sections** when drawer is fully expanded 