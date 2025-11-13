# Community Feed MVVM Refactoring

## Overview
The Community Feed feature has been refactored following MVVM architecture and broken down into smaller, maintainable files.

## Structure

### ViewModels (`/ViewModels/`)
- **CommunityFeedViewModel.swift** - Manages feed state, filtering, and post management
- **PostDetailViewModel.swift** - Handles post detail interactions (like, comment)
- **CreatePostViewModel.swift** - Manages create post form state and validation

### Views (`/Views/Community/`)

#### Main Views
- **CommunityFeedView.swift** - Main feed screen (refactored, uses ViewModel)
- **PostDetailView.swift** - Post detail screen (refactored, uses ViewModel)
- **CreatePostView.swift** - Create/compose post screen (refactored, uses ViewModel)

#### Components (`/Views/Community/Components/`)

##### Feed Components
- **FeedHeaderView.swift** - Logo, search bar, filter button
- **FilterPillsView.swift** - Horizontal scrolling filter pills
- **FloatingActionButton.swift** - Reusable FAB component
- **AIHighlightCarousel.swift** - AI-powered post carousel
- **MiniPostCard.swift** - Compact post card for carousel

##### Post Components
- **PostCardView.swift** - Full post card (already existed)
- **ReactionButton.swift** - Like/comment/share button (already existed)

##### Post Detail Components
- **PostDetailHeader.swift** - Back button, title, menu
- **PostDetailAuthorInfo.swift** - Author info with badge
- **PostDetailContent.swift** - Post text, media, movie card
- **PostDetailReactions.swift** - Like/comment/share/bookmark bar
- **PostDetailCommentsSection.swift** - Comments header and list
- **CommentRow.swift** - Individual comment item
- **CommentInputBar.swift** - Bottom comment input with send button

##### Create Post Components
- **TagButton.swift** - Hashtag/suggestion button
- **EmotionButton.swift** - Emotion selector button

## Benefits

1. **Separation of Concerns**
   - ViewModels handle business logic
   - Views focus on UI presentation
   - Components are reusable

2. **Maintainability**
   - Smaller files (< 200 lines each)
   - Easy to locate specific functionality
   - Clear responsibility for each file

3. **Testability**
   - ViewModels can be unit tested
   - Components can be tested in isolation
   - Mock data injection is easier

4. **Reusability**
   - Components can be used across different screens
   - Consistent UI patterns
   - DRY principle applied

5. **Scalability**
   - Easy to add new features
   - Simple to modify existing components
   - Clear architecture for new developers

## Navigation Flow

```
CommunityFeedView (NavigationStack)
  ├─> PostDetailView (NavigationLink)
  └─> CreatePostView (Sheet)
```

## Data Flow

```
View → ViewModel (User actions)
ViewModel → Model (Business logic)
Model → ViewModel (Data updates)
ViewModel → View (@Published properties)
```

## File Organization

```
MOVIQ-IOS/
├── ViewModels/
│   ├── CommunityFeedViewModel.swift
│   ├── PostDetailViewModel.swift
│   └── CreatePostViewModel.swift
└── Views/
    └── Community/
        ├── CommunityFeedView.swift
        ├── PostDetailView.swift
        ├── CreatePostView.swift
        ├── Components/
        │   ├── FeedHeaderView.swift
        │   ├── FilterPillsView.swift
        │   ├── FloatingActionButton.swift
        │   ├── AIHighlightCarousel.swift
        │   ├── MiniPostCard.swift
        │   ├── PostDetailHeader.swift
        │   ├── PostDetailAuthorInfo.swift
        │   ├── PostDetailContent.swift
        │   ├── PostDetailReactions.swift
        │   ├── PostDetailCommentsSection.swift
        │   ├── CommentRow.swift
        │   ├── CommentInputBar.swift
        │   ├── TagButton.swift
        │   └── EmotionButton.swift
        └── Elements/
            ├── PostCardView.swift
            └── ReactionButton.swift
```

## Notes

- All components follow SwiftUI best practices
- NavigationStack is used instead of NavigationView (iOS 16+)
- Transparent backgrounds maintained throughout
- Purple gradient theme (#A259FF, #7B2CBF) applied consistently
