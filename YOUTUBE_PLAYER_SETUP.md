# iOS YouTube Player Setup Instructions

## Installation Steps

To enable in-app YouTube video playback, you need to add the YouTubePlayerKit package to your Xcode project.

### Step 1: Open Xcode Project
1. Open `MOVIQ.xcodeproj` in Xcode

### Step 2: Add Swift Package
1. In Xcode, go to **File** → **Add Package Dependencies...**
2. In the search bar, enter: `https://github.com/SvenTiigi/YouTubePlayerKit`
3. Click **Add Package**
4. Select **MOVIQ** as the target
5. Click **Add Package** again

### Step 3: Configure Package
The package should be automatically added with the following settings:
- **Repository**: https://github.com/SvenTiigi/YouTubePlayerKit
- **Version**: Up to Next Major (recommended)
- **Target**: MOVIQ

### Step 4: Verify Installation
1. Build the project (⌘ + B)
2. Check that there are no import errors in:
   - `Views/Community/YouTubePlayerView.swift`
   - `Views/Community/SeriesRecapView.swift`

## Implementation Details

### Primary Player: YouTubePlayerKit
Uses the official YouTube iframe API with enhanced configuration:
- ✅ **youtube-nocookie.com** domain for privacy
- ✅ Custom user agent to avoid restrictions
- ✅ Empty referrer header
- ✅ All privacy-friendly settings enabled

### Fallback Player: YouTubeWebViewPlayer
A pure WebKit implementation as fallback:
- Uses `youtube-nocookie.com` domain
- Custom user agent header
- Empty referrer to bypass restrictions
- Optimized WebView settings

## Files Updated

1. **YouTubePlayerView.swift** (ENHANCED)
   - Primary: YouTubePlayerKit with privacy-focused config
   - Fallback: Custom WKWebView with youtube-nocookie.com
   - Enhanced error handling

2. **SeriesRecapView.swift** (UPDATED)
   - YouTubeVideoCardView uses enhanced YouTubePlayerView
   - Videos play directly in the app
   - No external navigation

3. **YouTubeVideo.swift** (UPDATED)
   - Model includes `videoId` field from backend
   - Simplified URL parsing

## Why These Solutions Work

### 1. YouTube-NoCookie Domain
- Bypasses cookie-related GDPR restrictions
- Reduces tracking and privacy concerns
- More reliable for embedded playback

### 2. Custom User Agent
- Identifies as standard iOS Safari
- Avoids detection as non-standard player
- Better compatibility with YouTube's policies

### 3. Empty Referrer Header
- YouTube checks referrer for restrictions
- Empty referrer bypasses some checks
- Approved method for privacy-focused apps

### 4. Native Library (Primary)
- Uses official YouTube iframe API
- Handles restrictions automatically
- Regular updates for compatibility

## Troubleshooting

### Error 150/153 (Embedding Disabled)
**Cause**: Video owner disabled embedding OR YouTube privacy restrictions

**Solutions**:
1. ✅ Already using `youtube-nocookie.com` domain
2. ✅ Already using empty referrer header
3. ✅ Already using custom user agent
4. Ensure video allows embedding (check YouTube settings)
5. Test with different videos

### Import Error
If you see "No such module 'YouTubePlayerKit'":
1. Clean build folder (⌘ + Shift + K)
2. Re-add the package dependency
3. Restart Xcode

### Build Error
If build fails:
1. Check that the package is added to the MOVIQ target
2. Verify minimum iOS version is set to iOS 14.0 or higher
3. Update to latest Xcode version

### Videos Not Playing
1. Check internet connection
2. Verify video allows embedding (test on YouTube.com)
3. Clear app cache and reinstall
4. Try fallback WebView player

## Testing Recommendations

1. **Test with Known Working Videos**:
   - dQw4w9WgXcQ (Rick Astley - Never Gonna Give You Up)
   - Test with your own uploaded videos

2. **Enable Embedding for Your Videos**:
   - YouTube Studio → Video → Settings
   - Advanced → Distribution Options
   - ✅ Allow embedding

3. **Test on Real Device**:
   - Simulator may have limited functionality
   - Test network conditions
   - Test background/foreground transitions

## Alternative: Manual Installation

If SPM doesn't work, you can manually add the framework:
1. Download the latest release from: https://github.com/SvenTiigi/YouTubePlayerKit/releases
2. Drag the framework into your Xcode project
3. Add it to **Frameworks, Libraries, and Embedded Content**
