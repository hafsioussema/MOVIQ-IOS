# 🎬 MOVIQ iOS - Architecture Visuelle de l'Onboarding

```
╔══════════════════════════════════════════════════════════════════════╗
║                    ARCHITECTURE GLOBALE DE L'APP                     ║
╚══════════════════════════════════════════════════════════════════════╝

┌────────────────────────────────────────────────────────────────────┐
│                          MOVIQApp.swift                            │
│                    Point d'entrée de l'app                         │
│                                                                    │
│                   body: some Scene {                               │
│                       WindowGroup {                                │
│                           SplashView()                             │
│                       }                                            │
│                   }                                                │
└────────────────────────────────────────────────────────────────────┘
                                   │
                                   ▼
┌────────────────────────────────────────────────────────────────────┐
│                          SplashView.swift                          │
│                      Affiche le splash 3s                          │
│                                                                    │
│  @AppStorage("hasSeenIntroOnboarding") var hasSeenIntro = false   │
│  @State private var showSplash = true                             │
│                                                                    │
│  Decision Tree:                                                   │
│  ├─ showSplash == true  → Splash Screen                          │
│  └─ showSplash == false                                          │
│      ├─ hasSeenIntro == false → IntroOnboardingView              │
│      └─ hasSeenIntro == true                                     │
│          ├─ isAuthenticated == false → LoginView                 │
│          └─ isAuthenticated == true                              │
│              ├─ profileComplete == false → OnboardingView        │
│              └─ profileComplete == true  → MainView              │
└────────────────────────────────────────────────────────────────────┘
```

---

## 📱 FLUX VISUEL DÉTAILLÉ

```
╔══════════════════════════════════════════════════════════════════════╗
║                        PREMIÈRE INSTALLATION                         ║
╚══════════════════════════════════════════════════════════════════════╝

    [1] App Launch
         │
         ▼
    ┌─────────┐
    │ Splash  │ ◄─── Durée: 3 secondes
    │ Screen  │      Animations: Logo, Texte, Glow
    └────┬────┘
         │
         ▼
    hasSeenIntroOnboarding?
         │
         ├─── FALSE (première fois)
         │
         ▼
    ┌─────────────────┐
    │  Intro          │
    │  Onboarding     │ ◄─── 6 pages informatives
    │                 │      Page 1: Welcome
    │  Pages:         │      Page 2: AI Recommendations
    │  ● ○ ○ ○ ○ ○   │      Page 3: Visual Recognition
    │                 │      Page 4: Smart Chatbot
    │  [Skip] [Next]  │      Page 5: Social Community
    └────┬────────────┘      Page 6: Multiplayer Games
         │
         ├─── Skip pressed
         │    ou
         └─── Get Started pressed
              │
              ▼
         hasSeenIntro = TRUE
         (Sauvegardé dans UserDefaults)
              │
              ▼
    ┌─────────────────┐
    │  Login Screen   │
    │  ou             │
    │  Home (si déjà  │
    │  connecté)      │
    └─────────────────┘


╔══════════════════════════════════════════════════════════════════════╗
║                        LANCEMENTS SUIVANTS                           ║
╚══════════════════════════════════════════════════════════════════════╝

    [2] App Launch
         │
         ▼
    ┌─────────┐
    │ Splash  │ ◄─── Durée: 3 secondes
    │ Screen  │
    └────┬────┘
         │
         ▼
    hasSeenIntroOnboarding?
         │
         └─── TRUE (déjà vu)
              │
              ▼
         isAuthenticated?
              │
              ├─── FALSE
              │    │
              │    ▼
              │   ┌─────────────┐
              │   │ Login       │
              │   │ Screen      │
              │   └─────────────┘
              │
              └─── TRUE
                   │
                   ▼
              profileComplete?
                   │
                   ├─── FALSE
                   │    │
                   │    ▼
                   │   ┌──────────────┐
                   │   │ Onboarding   │ ◄─── Collecte données
                   │   │ (User Data)  │      (Date, Genre, Bio)
                   │   └──────┬───────┘
                   │          │
                   │          ▼
                   │   ┌──────────────┐
                   │   │ Welcome      │ ◄─── Upload photo
                   │   │ Screen       │
                   │   └──────┬───────┘
                   │          │
                   └──────────┘
                              │
                              ▼
                         ┌─────────┐
                         │ Home /  │ ◄─── App principale
                         │ Main    │
                         └─────────┘
```

---

## 🎨 STRUCTURE DE IntroOnboardingView

```
╔══════════════════════════════════════════════════════════════════════╗
║                   IntroOnboardingView.swift                          ║
╚══════════════════════════════════════════════════════════════════════╝

┌──────────────────────────────────────────────────────────────────────┐
│                         ZStack (Layout principal)                    │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                  Background Layer                              │ │
│  │  ┌──────────────────────────────────────────────────────────┐ │ │
│  │  │ VideoBackgroundView(videoName: "background_video")       │ │ │
│  │  └──────────────────────────────────────────────────────────┘ │ │
│  │  ┌──────────────────────────────────────────────────────────┐ │ │
│  │  │ LinearGradient (Black → Purple)                          │ │ │
│  │  └──────────────────────────────────────────────────────────┘ │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                      │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                     VStack (Content)                           │ │
│  │                                                                │ │
│  │  ┌──────────────────────────────────────────────────────────┐ │ │
│  │  │ Logo MOVIQ                                               │ │ │
│  │  │   Image("moviq_logo")                                    │ │ │
│  │  │   .frame(width: 100, height: 100)                        │ │ │
│  │  │   + animations (opacity, scale)                          │ │ │
│  │  └──────────────────────────────────────────────────────────┘ │ │
│  │                                                                │ │
│  │  ┌──────────────────────────────────────────────────────────┐ │ │
│  │  │ TabView (Pages défilantes)                               │ │ │
│  │  │   selection: $currentPage (0-5)                          │ │ │
│  │  │                                                           │ │ │
│  │  │   ForEach(introPages) { page in                          │ │ │
│  │  │       IntroPageView(page: page)                          │ │ │
│  │  │   }                                                       │ │ │
│  │  │                                                           │ │ │
│  │  │   Style: PageTabViewStyle()                              │ │ │
│  │  │   Index: Dots automatiques ● ○ ○ ○ ○ ○                 │ │ │
│  │  └──────────────────────────────────────────────────────────┘ │ │
│  │                                                                │ │
│  │  ┌──────────────────────────────────────────────────────────┐ │ │
│  │  │ HStack (Navigation Buttons)                              │ │ │
│  │  │                                                           │ │ │
│  │  │   [Skip]                              [Next →]           │ │ │
│  │  │   (si pas dernière page)      ou                         │ │ │
│  │  │                                [Get Started ✓]           │ │ │
│  │  │                                (si dernière page)        │ │ │
│  │  └──────────────────────────────────────────────────────────┘ │ │
│  └────────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────────┘
```

---

## 📄 STRUCTURE DE IntroPageView

```
╔══════════════════════════════════════════════════════════════════════╗
║                      IntroPageView.swift                             ║
║                    (Une seule page d'intro)                          ║
╚══════════════════════════════════════════════════════════════════════╝

┌──────────────────────────────────────────────────────────────────────┐
│                    VStack (spacing: 30)                              │
│                                                                      │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                      Icon Container                            │ │
│  │  ┌──────────────────────────────────────────────────────────┐ │ │
│  │  │ ZStack                                                   │ │ │
│  │  │   ┌────────────────────────────────────────────────────┐ │ │ │
│  │  │   │ Circle (Glow Effect)                               │ │ │ │
│  │  │   │   .fill(Gradient)                                  │ │ │ │
│  │  │   │   .blur(radius: 20)                                │ │ │ │
│  │  │   │   .scaleEffect(animate ? 1.1 : 0.9)                │ │ │ │
│  │  │   └────────────────────────────────────────────────────┘ │ │ │
│  │  │   ┌────────────────────────────────────────────────────┐ │ │ │
│  │  │   │ Image(systemName: iconName)                        │ │ │ │
│  │  │   │   .font(.system(size: 70))                         │ │ │ │
│  │  │   │   .foregroundStyle(Gradient)                       │ │ │ │
│  │  │   │   .scaleEffect(animate ? 1 : 0.8)                  │ │ │ │
│  │  │   │   .opacity(animate ? 1 : 0)                        │ │ │ │
│  │  │   └────────────────────────────────────────────────────┘ │ │ │
│  │  └──────────────────────────────────────────────────────────┘ │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                      │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                       Title Text                               │ │
│  │   "Welcome to MOVIQ"                                           │ │
│  │   .font(.system(size: 30, weight: .bold))                      │ │
│  │   .foregroundColor(.white)                                     │ │
│  │   .opacity(animate ? 1 : 0)                                    │ │
│  │   .offset(y: animate ? 0 : 20)                                 │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                      │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                    Description Text                            │ │
│  │   "The intelligent cinema platform..."                         │ │
│  │   .font(.system(size: 17))                                     │ │
│  │   .foregroundColor(.white.opacity(0.85))                       │ │
│  │   .multilineTextAlignment(.center)                             │ │
│  │   .opacity(animate ? 1 : 0)                                    │ │
│  │   .offset(y: animate ? 0 : 20)                                 │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                      │
└──────────────────────────────────────────────────────────────────────┘

Animation Timing:
.onAppear {
    withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
        animate = true
    }
}
```

---

## 💾 STOCKAGE DES DONNÉES

```
╔══════════════════════════════════════════════════════════════════════╗
║                      UserDefaults Storage                            ║
╚══════════════════════════════════════════════════════════════════════╝

┌──────────────────────────────────────────────────────────────────────┐
│                      @AppStorage Wrapper                             │
│                                                                      │
│  @AppStorage("hasSeenIntroOnboarding")                               │
│  private var hasSeenIntro = false                                    │
│                                                                      │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                    UserDefaults.standard                       │ │
│  │                                                                │ │
│  │  Key: "hasSeenIntroOnboarding"                                 │ │
│  │                                                                │ │
│  │  Value:                                                        │ │
│  │    • false (défaut) ──► Afficher l'intro                      │ │
│  │    • true ───────────► Skip l'intro                           │ │
│  │                                                                │ │
│  │  Méthodes:                                                     │ │
│  │    • .bool(forKey:)  ──► Lire la valeur                       │ │
│  │    • .set(_:forKey:) ──► Écrire la valeur                     │ │
│  │    • .removeObject(forKey:) ──► Reset (dev)                   │ │
│  └────────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────────┘

Synchronisation automatique:
  SwiftUI observe @AppStorage
      │
      ├─ hasSeenIntro change
      │
      ▼
  View se met à jour automatiquement
      │
      ▼
  Navigation vers Login/Home
```

---

## 🎯 LES 6 PAGES EN DÉTAIL

```
╔══════════════════════════════════════════════════════════════════════╗
║                         PAGE 1 - WELCOME                             ║
╚══════════════════════════════════════════════════════════════════════╝

    Icon: 🎬 film.stack
    Title: "Welcome to MOVIQ"
    Description: "The intelligent cinema platform that
                  revolutionizes your movie experience with AI,
                  social features, and interactive entertainment."


╔══════════════════════════════════════════════════════════════════════╗
║                    PAGE 2 - AI RECOMMENDATIONS                       ║
╚══════════════════════════════════════════════════════════════════════╝

    Icon: 🧠 brain.head.profile
    Title: "AI-Powered Recommendations"
    Description: "Get personalized movie suggestions based on
                  your mood, emotions, and preferences. Let AI
                  understand what you want to watch."


╔══════════════════════════════════════════════════════════════════════╗
║                   PAGE 3 - VISUAL RECOGNITION                        ║
╚══════════════════════════════════════════════════════════════════════╝

    Icon: 📷 camera.viewfinder
    Title: "Visual Recognition"
    Description: "Identify movies instantly from screenshots or
                  scenes. Point your camera and discover films
                  in seconds."


╔══════════════════════════════════════════════════════════════════════╗
║                      PAGE 4 - SMART CHATBOT                          ║
╚══════════════════════════════════════════════════════════════════════╝

    Icon: 💬 bubble.left.and.bubble.right
    Title: "Smart Chatbot"
    Description: "Chat with our AI assistant about movies, get
                  recommendations, discuss plot details, and
                  explore cinema like never before."


╔══════════════════════════════════════════════════════════════════════╗
║                    PAGE 5 - SOCIAL COMMUNITY                         ║
╚══════════════════════════════════════════════════════════════════════╝

    Icon: 👥 person.3
    Title: "Social Community"
    Description: "Connect with fellow cinema lovers, share
                  reviews, create lists, and discover what's
                  trending in your network."


╔══════════════════════════════════════════════════════════════════════╗
║                   PAGE 6 - MULTIPLAYER GAMES                         ║
╚══════════════════════════════════════════════════════════════════════╝

    Icon: 🎮 gamecontroller
    Title: "Multiplayer Games"
    Description: "Challenge friends with cinema quizzes, trivia
                  games, and interactive challenges. Make movie
                  discovery fun!"
```

---

## 🔧 OUTILS DE DÉVELOPPEMENT

```
╔══════════════════════════════════════════════════════════════════════╗
║                    DeveloperSettingsView.swift                       ║
╚══════════════════════════════════════════════════════════════════════╝

┌──────────────────────────────────────────────────────────────────────┐
│                      Developer Tools Panel                           │
│                                                                      │
│  Section: Onboarding Controls                                       │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │ Intro Onboarding Seen:  [Yes/No]                               │ │
│  │                                                                 │ │
│  │ [🔄 Reset Intro Onboarding]                                    │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                      │
│  Section: Authentication                                            │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │ [🚪 Logout]                                                     │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                      │
│  Usage:                                                             │
│    1. Cliquer sur "Reset Intro Onboarding"                         │
│    2. Redémarrer l'app (CMD+R)                                     │
│    3. L'intro s'affiche à nouveau                                  │
└──────────────────────────────────────────────────────────────────────┘
```

---

## 📊 MÉTRIQUES & PERFORMANCE

```
╔══════════════════════════════════════════════════════════════════════╗
║                      PERFORMANCE METRICS                             ║
╚══════════════════════════════════════════════════════════════════════╝

┌──────────────────────────────────────────────────────────────────────┐
│  Fichier: IntroOnboardingView.swift                                  │
│  ├─ Lignes de code: ~240                                             │
│  ├─ Composants: 2 (IntroOnboardingView + IntroPageView)             │
│  └─ Modèles: 1 (IntroPage)                                           │
│                                                                      │
│  Animations:                                                         │
│  ├─ Apparition logo: 0.8s ease-out                                  │
│  ├─ Apparition page: 0.8s ease-out + 0.2s delay                     │
│  ├─ Transition pages: Auto (TabView)                                │
│  └─ Glow effect: 2s repeat forever                                  │
│                                                                      │
│  Mémoire:                                                            │
│  ├─ UserDefaults: 1 boolean (négligeable)                           │
│  ├─ États SwiftUI: 2 @State vars                                    │
│  └─ Pas de caching nécessaire                                       │
│                                                                      │
│  Temps de chargement:                                                │
│  ├─ Splash: 3 secondes (intentionnel)                               │
│  ├─ Intro load: < 100ms                                             │
│  └─ Navigation: < 50ms                                               │
└──────────────────────────────────────────────────────────────────────┘
```

---

## 🎨 PALETTE DE COULEURS

```
╔══════════════════════════════════════════════════════════════════════╗
║                         COLOR SCHEME                                 ║
╚══════════════════════════════════════════════════════════════════════╝

Background:
  ┌────────────────────┐
  │ Video Background   │ ───► "background_video"
  └────────────────────┘
  ┌────────────────────┐
  │ Black Overlay      │ ───► opacity: 0.75
  └────────────────────┘
  ┌────────────────────┐
  │ Purple Gradient    │ ───► primaryPurple opacity: 0.6
  └────────────────────┘

Text:
  ┌────────────────────┐
  │ Title              │ ───► white
  └────────────────────┘
  ┌────────────────────┐
  │ Description        │ ───► white opacity: 0.85
  └────────────────────┘

Buttons:
  ┌────────────────────┐
  │ Skip               │ ───► white opacity: 0.7
  └────────────────────┘
  ┌────────────────────┐
  │ Next / Get Started │ ───► white + purple gradient background
  └────────────────────┘

Icons:
  ┌────────────────────┐
  │ SF Symbol          │ ───► white → purple gradient
  └────────────────────┘
```

---

**📅 Dernière mise à jour** : 10 Novembre 2025  
**🎨 Design** : SwiftUI Native  
**📱 Compatibilité** : iOS 15+
