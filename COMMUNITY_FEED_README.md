# Community Feed Feature - MOVIQ iOS

## Overview
A fully-featured, AI-powered community feed screen for MOVIQ with gamification elements, emotion tagging, watch groups, and personalized content.

## Files Created

### Models
- **`Models/FeedModels.swift`**
  - `UserModel` - User profile with level, badges, followers
  - `PostModel` - Post content with media, emotions, movie links, watch groups
  - `CommentModel` - User comments with timestamps
  - `WatchGroupInfo` - Watch party scheduling info
  - `Emotion` enum - Color-coded emotion tags (happy, sad, thriller, etc.)
  - Mock data for testing

### Views
- **`Views/CommunityFeedView.swift`**
  - Main feed with scrollable posts
  - Top bar with search/filter icons
  - Mood filter chips (Happy, Sad, Thriller, etc.)
  - Floating action button (FAB) to create posts
  - Create post sheet
  - Integrated with MainView's bottom navigation

- **`Views/PostCardView.swift`**
  - Author section with avatar, username, level, badges, follower count
  - Post text content
  - Media carousel placeholder (images/videos)
  - Movie link cards with poster and genre tags
  - Emotion tags with color coding
  - AI-suggested hashtag chips (#Drama, #Emotional, etc.)
  - Reaction buttons (like, comment, share, bookmark) with animations
  - Comments preview (top 3 comments)
  - "View all comments" link
  - Trending post indicator (flame icon, gold border)
  - Watch group info display

- **`Views/ReactionButton.swift`**
  - Animated like/comment/share buttons
  - Tap to toggle with spring animation
  - Counter display
  - Customizable icon and tint color

- **`Views/CommunityTabBarView.swift`**
  - Bottom navigation bar (Home, Groups, Chat, Alerts, Profile)
  - Purple active state, white inactive
  - Integrated into `MainView` (not used separately now)

### Utilities
- **`Utils/DateFormatter+Extension.swift`**
  - Feed date formatter (relative times)
  - Comment date formatter
  - `timeAgoDisplay()` helper (e.g., "2h ago", "5m ago")

## Integration

The Community Feed is integrated into the main app navigation:

1. **Entry Point**: `SplashView` → Authenticated users → `MainView`
2. **Navigation**: Bottom tab "Community" → `CommunityFeedView`
3. **Flow**: Login/Onboarding → MainView → Tap "Community" tab

## Features Implemented

### ✅ Feed Functionality
- [x] Scrollable list of posts with lazy loading
- [x] Top bar with app branding, search, filter icons
- [x] Mood filter chips (tap to filter by emotion)
- [x] Floating action button to create new posts
- [x] Real-time post insertion (new posts appear at top with animation)

### ✅ Post Cards
- [x] Author info: avatar, username, level, badges, followers, timestamp
- [x] Text content with emoji support
- [x] Media placeholders (images/videos in horizontal scroll)
- [x] Movie links with poster thumbnail, title, genre tag
- [x] Emotion tags with color-coded badges
- [x] AI-suggested hashtags displayed as purple chips
- [x] Interaction buttons: like, comment, share, bookmark
- [x] Animated reactions (spring bounce on tap)
- [x] Comments preview (top 3 with "View all" link)
- [x] Trending indicator (flame icon for hot posts)

### ✅ Watch Groups
- [x] Watch group post type detection
- [x] Display scheduled time and participant avatars
- [x] "Join" button UI (placeholder action)

### ✅ Gamification
- [x] User levels displayed on posts
- [x] Badge system (Critic, Top Fan, Host, etc.)
- [x] Trending post highlights (gold border)
- [x] Visual rewards for engagement (purple glow on badges)

### ✅ AI Features
- [x] Emotion detection and tagging
- [x] Suggested hashtags displayed as chips
- [x] Mood-based filtering
- [x] Personalized feed sorting (mock data ready for backend)

### ✅ Animations
- [x] Smooth scroll performance with LazyVStack
- [x] Spring animations on reaction buttons
- [x] Fade-in for new posts
- [x] Scale effects on taps
- [x] Glow effects on purple elements

### ✅ Design System
- [x] Dark mode with deep purple gradients
- [x] Rounded corners (12-16px) on all cards
- [x] Soft shadows for depth
- [x] White/light gray text for readability
- [x] Vibrant purple for primary actions
- [x] Color-coded emotion tags
- [x] Minimalistic, spacious layout

## Usage

### Running the App
```bash
# Open the Xcode project
open MOVIQ-IOS/MOVIQ.xcodeproj

# Build and run on simulator (Cmd+R)
# Navigate: Login → Complete onboarding → Tap "Community" tab
```

### Testing with SwiftUI Previews
```swift
// In Xcode, open any view file and use Canvas preview:
// - CommunityFeedView_Previews
// - PostCardView_Previews
// - ReactionButton_Previews
// - CommunityTabBarView_Previews
```

### Creating New Posts
1. Tap the purple **+** FAB button (bottom-right)
2. Enter text in the TextEditor
3. Tap **Post** button
4. New post appears at top of feed with fade-in animation

### Filtering by Mood
1. Tap any mood chip (Happy, Sad, Thriller, etc.) in the horizontal scroll
2. Feed filters to show only posts with that emotion
3. Tap again to clear filter

## Mock Data

The app includes 3 sample posts in `PostModel.mockPosts()`:
1. **Carla's Thriller Post** - Trending, with comments, movie link
2. **Alice's Watch Group** - Watch party invitation with participants
3. **Bob's Meme Post** - Simple text-only happy post

### Customizing Mock Data
Edit `Models/FeedModels.swift`:
```swift
extension PostModel {
    static func mockPosts() -> [PostModel] {
        // Add more posts here
    }
}
```

## Next Steps (Backend Integration)

### API Endpoints Needed
```swift
// Fetch feed posts
GET /api/feed?mood=thriller&page=1

// Create new post
POST /api/posts
Body: { "text": "...", "emotion": "happy", "movieId": "..." }

// Like/unlike post
POST /api/posts/:id/like

// Add comment
POST /api/posts/:id/comments
Body: { "content": "..." }

// Join watch group
POST /api/watch-groups/:id/join
```

### Connecting to Backend
1. Create `FeedService.swift` with network calls
2. Replace mock data with API responses
3. Add pull-to-refresh on feed
4. Implement infinite scroll pagination
5. Add real-time updates (WebSocket or polling)

### Additional Features to Implement
- [ ] Full comment view with replies
- [ ] User profile tap navigation
- [ ] Movie poster tap → movie detail view
- [ ] Watch group scheduling UI
- [ ] Notification badge on bell icon
- [ ] Search functionality
- [ ] Filter/sort modal
- [ ] Share sheet integration
- [ ] Image/video picker for post creation
- [ ] @ mentions and # hashtag suggestions while typing
- [ ] Reaction types (heart, fire, laugh, etc.)

## Design Patterns Used

- **MVVM**: Views observe `@State` and `@Published` properties
- **Composition**: Small reusable components (ReactionButton, chips)
- **Lazy Loading**: LazyVStack for performance with large lists
- **Animations**: SwiftUI spring/easeInOut for smooth UX
- **Mock Data**: Testable without backend dependency

## Accessibility (Future)

- [ ] VoiceOver labels on all buttons/icons
- [ ] Dynamic Type support for text scaling
- [ ] High contrast mode colors
- [ ] Haptic feedback on interactions

## Performance Considerations

- Using `LazyVStack` for efficient memory usage
- Image loading should use async/cached library (e.g., Kingfisher)
- Pagination recommended for feeds > 50 posts
- Consider local caching (CoreData/Realm) for offline support

---

**Status**: ✅ Complete and integrated  
**Last Updated**: Nov 12, 2025  
**Platform**: iOS 15+, SwiftUI
