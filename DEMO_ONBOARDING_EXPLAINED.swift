//
//  DEMO - Comment fonctionne l'Intro Onboarding
//  
//  Ce fichier explique le fonctionnement de l'intro onboarding
//  avec des exemples de code commentés
//

import SwiftUI

// ============================================================
// 1. LE MODÈLE DE DONNÉES
// ============================================================

/*
 Une page d'intro contient simplement :
 - Un identifiant unique (UUID)
 - Une icône (nom SF Symbol)
 - Un titre
 - Une description
 */

struct IntroPageExample {
    let id = UUID()
    let iconName: String      // Ex: "film.stack"
    let title: String         // Ex: "Welcome to MOVIQ"
    let description: String   // Ex: "Your intelligent cinema..."
}

// Les 6 pages sont définies dans un tableau
let examplePages = [
    IntroPageExample(
        iconName: "film.stack",
        title: "Welcome to MOVIQ",
        description: "The intelligent cinema platform..."
    ),
    // ... 5 autres pages
]


// ============================================================
// 2. LA VUE PRINCIPALE - IntroOnboardingView
// ============================================================

/*
 Cette vue gère :
 - L'affichage des pages avec TabView
 - La pagination (dots automatiques)
 - Les boutons Skip et Next/Get Started
 - Le marquage "hasSeenIntro = true" à la fin
 */

struct IntroOnboardingViewExample: View {
    @Binding var hasSeenIntro: Bool    // False au début, True après
    @State private var currentPage = 0  // Index de la page actuelle (0-5)
    
    var body: some View {
        ZStack {
            // Fond (vidéo + gradient)
            backgroundLayer
            
            VStack {
                // Logo en haut
                logoView
                
                // Pages défilantes
                TabView(selection: $currentPage) {
                    ForEach(0..<6) { index in
                        // Chaque page affichée ici
                        Text("Page \(index + 1)")
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle())  // Style avec dots
                
                // Boutons en bas
                navigationButtons
            }
        }
    }
    
    // Exemple de fond (simplifié)
    var backgroundLayer: some View {
        LinearGradient(
            colors: [.black, .purple],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
    
    var logoView: some View {
        Image("moviq_logo")
            .resizable()
            .frame(width: 100, height: 100)
    }
    
    var navigationButtons: some View {
        HStack {
            // Skip (sauf sur la dernière page)
            if currentPage < 5 {
                Button("Skip") {
                    hasSeenIntro = true  // ✅ Marquer comme vu
                }
            }
            
            Spacer()
            
            // Next ou Get Started
            Button(currentPage < 5 ? "Next" : "Get Started") {
                if currentPage < 5 {
                    currentPage += 1  // Page suivante
                } else {
                    hasSeenIntro = true  // ✅ Marquer comme vu
                }
            }
        }
    }
}


// ============================================================
// 3. UNE PAGE INDIVIDUELLE - IntroPageView
// ============================================================

/*
 Affiche le contenu d'une seule page :
 - Icône animée au centre
 - Titre en gras
 - Description explicative
 */

struct IntroPageViewExample: View {
    let iconName: String
    let title: String
    let description: String
    
    @State private var animate = false
    
    var body: some View {
        VStack(spacing: 30) {
            // ✨ Icône avec animation
            Image(systemName: iconName)
                .font(.system(size: 70))
                .foregroundColor(.white)
                .scaleEffect(animate ? 1 : 0.8)
                .opacity(animate ? 1 : 0)
            
            // 📝 Titre
            Text(title)
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(.white)
                .opacity(animate ? 1 : 0)
            
            // 📄 Description
            Text(description)
                .font(.system(size: 17))
                .foregroundColor(.white.opacity(0.85))
                .multilineTextAlignment(.center)
                .opacity(animate ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animate = true
            }
        }
    }
}


// ============================================================
// 4. INTÉGRATION DANS SPLASH - SplashView
// ============================================================

/*
 Le SplashView décide quoi afficher après le splash :
 
 1. Si hasSeenIntroOnboarding = false → IntroOnboardingView
 2. Sinon → Login ou Home selon l'authentification
 */

struct SplashViewExample: View {
    @AppStorage("hasSeenIntroOnboarding") private var hasSeenIntro = false
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            if showSplash {
                // Splash pendant 3 secondes
                Text("MOVIQ")
                    .font(.largeTitle)
            } else if !hasSeenIntro {
                // 🎬 Intro onboarding (première fois)
                Text("Intro Onboarding Here")
                // IntroOnboardingView(hasSeenIntro: $hasSeenIntro)
            } else {
                // 🏠 Login ou Home
                Text("Login / Home Here")
            }
        }
        .onAppear {
            // Cacher le splash après 3 secondes
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                showSplash = false
            }
        }
    }
}


// ============================================================
// 5. STOCKAGE - UserDefaults
// ============================================================

/*
 La clé "hasSeenIntroOnboarding" est stockée dans UserDefaults
 
 Valeurs possibles :
 - false (défaut) → L'utilisateur n'a jamais vu l'intro
 - true → L'utilisateur a vu l'intro (skip ou terminé)
 
 Pour réinitialiser :
 */

func resetIntroOnboarding() {
    UserDefaults.standard.set(false, forKey: "hasSeenIntroOnboarding")
    // Puis redémarrer l'app
}

func hasUserSeenIntro() -> Bool {
    return UserDefaults.standard.bool(forKey: "hasSeenIntroOnboarding")
}


// ============================================================
// 6. FLUX COMPLET RÉSUMÉ
// ============================================================

/*
 ┌─────────────┐
 │  App Start  │
 └──────┬──────┘
        │
        ▼
 ┌─────────────┐
 │   Splash    │  (3 secondes)
 │   Screen    │
 └──────┬──────┘
        │
        ▼
 ┌─────────────────────────┐
 │ hasSeenIntroOnboarding? │
 └──────┬──────────┬────────┘
        │          │
    false       true
        │          │
        ▼          ▼
 ┌──────────┐  ┌──────────┐
 │  Intro   │  │ Login/   │
 │Onboarding│  │  Home    │
 └──────┬───┘  └──────────┘
        │
    Skip/Finish
        │
        ▼
 ┌──────────────────┐
 │ hasSeenIntro = T │
 │   (Save State)   │
 └──────┬───────────┘
        │
        ▼
 ┌──────────┐
 │ Login/   │
 │  Home    │
 └──────────┘
 */


// ============================================================
// 7. EXEMPLE D'UTILISATION DANS UN VRAI PROJET
// ============================================================

/*
 Dans MOVIQApp.swift :
 
 @main
 struct MOVIQApp: App {
     var body: some Scene {
         WindowGroup {
             SplashView()  // Point d'entrée
         }
     }
 }
 
 ---
 
 Dans SplashView.swift :
 
 struct SplashView: View {
     @AppStorage("hasSeenIntroOnboarding") var hasSeenIntro = false
     @State private var showSplash = true
     
     var body: some View {
         if showSplash {
             // Afficher splash
         } else if !hasSeenIntro {
             IntroOnboardingView(hasSeenIntro: $hasSeenIntro)
         } else {
             // Login ou Home
         }
     }
 }
 
 ---
 
 Dans IntroOnboardingView.swift :
 
 struct IntroOnboardingView: View {
     @Binding var hasSeenIntro: Bool
     @State private var currentPage = 0
     
     var body: some View {
         // TabView avec 6 pages
         // Boutons Skip et Next
         // À la fin : hasSeenIntro = true
     }
 }
 */


// ============================================================
// 8. DÉBOGAGE ET TESTS
// ============================================================

/*
 Pour tester l'onboarding plusieurs fois :
 
 1. Via DeveloperSettingsView :
    - Ouvrir la vue de dev
    - Cliquer sur "Reset Intro Onboarding"
    - Redémarrer l'app
 
 2. Via Console Xcode :
    UserDefaults.standard.set(false, forKey: "hasSeenIntroOnboarding")
 
 3. Supprimer et réinstaller l'app
    - Comme un vrai utilisateur la première fois
 
 Pour vérifier l'état actuel :
 */

func debugIntroState() {
    let hasSeenIntro = UserDefaults.standard.bool(forKey: "hasSeenIntroOnboarding")
    print("📱 Has seen intro: \(hasSeenIntro)")
    
    if hasSeenIntro {
        print("✅ User has completed intro")
    } else {
        print("⏳ User should see intro")
    }
}


// ============================================================
// 9. PERSONNALISATION
// ============================================================

/*
 Pour modifier le contenu :
 
 1. Changer les pages dans IntroOnboardingView.swift :
 */

let customIntroPages = [
    IntroPageExample(
        iconName: "star.fill",           // ← Changer l'icône
        title: "Votre Nouveau Titre",    // ← Changer le titre
        description: "Votre description" // ← Changer le texte
    ),
    // Ajouter plus de pages...
]

/*
 2. Modifier les couleurs :
 */

var customBackground: some View {
    LinearGradient(
        colors: [.blue, .purple],  // ← Vos couleurs
        startPoint: .top,
        endPoint: .bottom
    )
}

/*
 3. Changer les animations :
 */

func customAnimation() {
    withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
        // Votre animation
    }
}


// ============================================================
// 10. BONNES PRATIQUES
// ============================================================

/*
 ✅ À FAIRE :
 - Garder les pages courtes et claires
 - Utiliser des icônes reconnaissables
 - Permettre de skip facilement
 - Stocker l'état avec @AppStorage
 - Tester sur différents écrans
 
 ❌ À ÉVITER :
 - Trop de pages (max 5-6)
 - Texte trop long
 - Forcer l'utilisateur à tout voir
 - Bloquer l'accès à l'app
 - Oublier de sauvegarder l'état
 
 🎯 OBJECTIF :
 - Informer rapidement
 - Créer une première impression positive
 - Ne pas frustrer l'utilisateur
 - Donner envie d'utiliser l'app
 */


// ============================================================
// FIN DU DEMO
// ============================================================

/*
 Ce fichier est à but éducatif uniquement.
 Le code réel se trouve dans :
 - IntroOnboardingView.swift
 - SplashView.swift
 - OnboardingData.swift
 
 Pour plus d'informations :
 - GUIDE_ONBOARDING_FR.md
 - INTRO_ONBOARDING_IMPLEMENTATION.md
 - README_ONBOARDING.md
 */
