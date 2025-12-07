# MOVIQ iOS - Gemini Film Detection Integration

## Quick Start Guide

This document explains how to build and run the MOVIQ iOS app with the new Gemini-based film detection system.

## Prerequisites

- macOS 12.0 or later
- Xcode 15.0 or later
- CocoaPods (optional, for dependency management)
- Running MOVIQ API backend (http://localhost:3000)

## Setup

### 1. Clone and Open Project

```bash
cd MOVIQ-IOS
open MOVIQ.xcodeproj
```

### 2. Configure Backend URL

Open `MOVIQ/Config/AppConfig.swift` and update the baseURL:

**For Development** (already configured):
```swift
return "http://localhost:3000"
```

**For Staging/Production**:
```swift
return "https://your-api-domain.com"
```

### 3. Build and Run

```bash
# Using Xcode UI
Cmd + B    # Build
Cmd + R    # Run

# Or using command line
xcodebuild -scheme MOVIQ -destination generic/platform=iOS
```

## Architecture

### Key Components

**Services**:
- `APIService` - Base HTTP client for all API calls
- `GeminiService` - Specialized service for film detection
- `RecommendationService` - Movie recommendations

**ViewModels**:
- `VisionViewModel` - Manages film detection UI state

**Views**:
- `VisionView` - Main UI for image analysis
- `RecommandationHomeView` - Navigation hub

## Features

### 1. Film Detection Modes

#### Ambiance Analysis (existing)
- Analyzes mood and color palette
- Recommends movies based on atmosphere
- Uses recommendation service

#### Actor Detection (new - Gemini)
- Identifies actors in images
- Shows confidence scores
- Enables actor-based recommendations

#### Movie Poster Detection (new - Gemini)
- Recognizes movie posters
- Extracts movie information
- Suggests similar movies

### 2. Usage Flow

1. **Select Image**: Choose from Photos library
2. **Choose Type**: Select analysis mode (ambiance/actor/movie)
3. **Analyze**: Send to backend Gemini API
4. **Results**: Display detected subjects with confidence
5. **Confirm**: Validate detection quality

### 3. Error Handling

The app handles various error scenarios:

```swift
// Network errors
- Connection timeout
- Server unavailable
- Invalid response

// Processing errors
- Image too large
- Unsupported format
- Processing timeout

// UI feedback
- Loading spinner
- Error messages
- Retry options
```

## API Integration

### Request Flow

```
iPhone App
   ↓
[GeminiService.detectFilmSubjects()]
   ↓
POST /api/vision/gemini/detect-film-subjects
   ↓
[MOVIQ Backend]
   ↓
Google Gemini API
   ↓
[Analysis Result]
   ↓
Return JSON
   ↓
[Parse & Display in UI]
```

### Example Usage in Code

```swift
// In VisionViewModel
func analyzeImage(_ image: UIImage, analysisType: String) {
    isLoading = true
    
    Task {
        do {
            // Call Gemini service
            let result = try await geminiService.detectFilmSubjects(
                imageData: image,
                mimeType: "image/jpeg"
            )
            
            // Update UI on main thread
            DispatchQueue.main.async {
                self.confidence = result.confidence ?? 0.0
                self.detectedSubjects = result.subjects
                self.detectedItems = result.subjects.map { 
                    "\($0.label) (\($0.type))"
                }
                self.isLoading = false
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
}
```

## Configuration

### AppConfig.swift

All configuration is centralized in `AppConfig.swift`:

```swift
// API Endpoints
AppConfig.baseURL
AppConfig.Gemini.detectFilmSubjectsEndpoint
AppConfig.Gemini.analyzeFilmImageEndpoint

// Image Processing
AppConfig.ImageProcessing.jpegCompressionQuality
AppConfig.ImageProcessing.supportedMimeTypes

// Feature Flags
AppConfig.Features.useGeminiForFilmDetection
AppConfig.Features.enableDetailedLogging
```

### Update for Your Environment

1. **Development**: localhost:3000 (default)
2. **Staging**: staging-api.moviq.com
3. **Production**: api.moviq.com

## Testing

### Manual Testing

1. **Launch App**: Run on simulator or device
2. **Navigate**: Go to "Vision & Analysis" tab
3. **Select Image**: Choose "Actor" or "Movie" type
4. **Pick Image**: Select from Photos
5. **Verify**: Check detected subjects and confidence scores

### Test Cases

| Case | Steps | Expected Result |
|------|-------|-----------------|
| Actor Detection | Select actor image, choose "actor" | Shows actor name with high confidence |
| Movie Poster | Select poster image, choose "movie" | Shows movie title with high confidence |
| Invalid Image | Select random image | Shows low confidence or no subjects |
| No Film Content | Select landscape photo | Shows "not_film" decision |
| Network Error | Disable wifi, attempt analysis | Shows error message with retry |

### Debugging

Enable detailed logging in `AppConfig.swift`:

```swift
struct Features {
    static let enableDetailedLogging = true  // Set to true
}
```

Then check Xcode console for:
- API request details
- Response data
- Parsing information

## Performance Tips

### Image Optimization
- Resize large images before upload
- Use JPEG compression (quality 0.8)
- Max dimension: 1024px

### Network
- Test on real device (simulator may be slower)
- Monitor network tab in Xcode
- Check backend logs for bottlenecks

### UI
- Show loading spinner during processing
- Disable buttons while loading
- Display error messages clearly

## Troubleshooting

### Issue: "Connection refused"
**Solution**: Ensure backend is running at configured URL
```bash
cd MOVIQ-api
npm run start:dev
```

### Issue: "Invalid response format"
**Solution**: Backend might be returning wrong format
- Check `gemini.service.ts` prompt
- Verify Gemini API response
- Check error logs

### Issue: "Timeout"
**Solution**: Increase timeout or check network
- Network might be slow
- Gemini API might be overloaded
- Try again with a smaller image

### Issue: "Authorization failed"
**Solution**: Token might be expired
- Log out and log back in
- Check token in Keychain
- Verify auth headers in APIService

## Building for Release

### 1. Update Version
```
Xcode > General > Version: 1.0.0
```

### 2. Update Configuration
```swift
#else
return "https://api.moviq.com"  // Production URL
#endif
```

### 3. Archive and Submit
```
Xcode > Product > Archive
```

## Support

### Logs Location
```
Xcode > Window > Devices and Simulators > Device > Console
```

### Enable Network Debugging
```swift
// In APIService
print("📥 API Response: \(String(data: data, encoding: .utf8))")
```

### Contact Backend Team
If you suspect backend issues, check:
- `/api/vision/gemini/detect-film-subjects` response
- Gemini API quota and errors
- Server logs

## Future Enhancements

- [ ] Local image caching
- [ ] Batch processing UI
- [ ] Custom model training
- [ ] Offline detection mode
- [ ] AR visualization
- [ ] Real-time video analysis

## Resources

- [Apple Vision Framework](https://developer.apple.com/documentation/vision)
- [URLSession Documentation](https://developer.apple.com/documentation/foundation/urlsession)
- [Async/Await Guide](https://developer.apple.com/videos/play/wwdc2021/10132/)
- [Google Generative AI](https://ai.google.dev/)

## Version History

### v1.0.0 (Current)
- ✅ Gemini film detection integration
- ✅ Actor and movie poster detection
- ✅ Confidence scoring
- ✅ Error handling and retry logic

### v0.9.0 (Previous)
- Face++ based detection (deprecated)
- Dataset-driven analysis

## License

This project is part of MOVIQ. All rights reserved.
