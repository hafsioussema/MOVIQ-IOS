# 🎬 Guide Rapide - Onboarding MOVIQ iOS

## 🚀 Ce qui a été implémenté

Un **onboarding informatif** qui s'affiche après le splash screen lors de la **première installation** de l'application.

## ✨ Fonctionnalités

### 1. **Intro Onboarding** (Nouveau)
- 📱 6 pages informatives présentant MOVIQ
- 🎨 Design élégant avec animations
- ⏭️ Boutons "Skip" et "Next"
- ✅ Affiché **une seule fois** à la première installation

### 2. **User Onboarding** (Existant - Inchangé)
- 👤 Collecte des données utilisateur après login
- 📝 Date de naissance, genre, bio
- 🎉 Écran de bienvenue avec upload photo

## 📋 Contenu de l'Intro Onboarding

| Page | Icône | Sujet | Description |
|------|-------|-------|-------------|
| 1 | 🎬 | Bienvenue | Introduction à MOVIQ |
| 2 | 🧠 | IA | Recommandations basées sur l'humeur |
| 3 | 📷 | Reconnaissance | Identifier films par image |
| 4 | 💬 | Chatbot | Assistant IA pour le cinéma |
| 5 | 👥 | Social | Communauté de cinéphiles |
| 6 | 🎮 | Jeux | Quiz et défis multijoueurs |

## 🔄 Flux de l'Application

```
1. Première Installation
   Splash (3s) → Intro Onboarding (6 pages) → Login

2. Installations Suivantes
   Splash (3s) → Login (si déconnecté)
   Splash (3s) → Home (si connecté)

3. Premier Login (Profil Incomplet)
   Login → User Onboarding → Welcome → Home

4. Logins Suivants (Profil Complet)
   Login → Home
```

## 🧪 Tests & Développement

### Réinitialiser l'Onboarding

**Option 1 : Via Developer Settings** (Recommandé)
1. Ajouter `DeveloperSettingsView` à votre navigation
2. Utiliser le bouton "Reset Intro Onboarding"
3. Redémarrer l'app

**Option 2 : Via Code**
```swift
UserDefaults.standard.removeObject(forKey: "hasSeenIntroOnboarding")
```

**Option 3 : Supprimer l'app**
- Désinstaller et réinstaller l'app

### Tester les Différents États

```swift
// Voir l'intro onboarding
UserDefaults.standard.set(false, forKey: "hasSeenIntroOnboarding")

// Skip l'intro onboarding
UserDefaults.standard.set(true, forKey: "hasSeenIntroOnboarding")
```

## 📁 Fichiers Créés/Modifiés

### Nouveaux Fichiers
- ✅ `IntroOnboardingView.swift` - Vue principale de l'intro
- ✅ `DeveloperSettingsView.swift` - Outils de développement
- ✅ `INTRO_ONBOARDING_IMPLEMENTATION.md` - Documentation technique

### Fichiers Modifiés
- ✏️ `SplashView.swift` - Navigation vers intro
- ✏️ `OnboardingView.swift` - Cleanup
- ✏️ `OnboardingData.swift` - Mise à jour des textes

## 🎨 Personnalisation

### Modifier le Contenu des Pages

Éditez `IntroOnboardingView.swift` :

```swift
let introPages = [
    IntroPage(
        iconName: "film.stack",  // Icône SF Symbol
        title: "Votre Titre",    // Titre de la page
        description: "Votre description détaillée..."
    ),
    // ... autres pages
]
```

### Icônes SF Symbols Disponibles
- `film.stack`, `popcorn`, `ticket` - Cinéma
- `brain`, `sparkles`, `wand.and.stars` - IA
- `camera`, `viewfinder.circle` - Photo
- `message`, `bubble.left.and.bubble.right` - Chat
- `person.3`, `heart`, `star` - Social
- `gamecontroller`, `trophy`, `puzzlepiece` - Jeux

### Modifier les Couleurs

Dans `IntroOnboardingView.swift` :
```swift
.background(
    LinearGradient(
        colors: [Color.primaryPurple, Color.purple.opacity(0.7)],
        // Changez les couleurs ici
    )
)
```

## 🐛 Problèmes Courants

### L'intro ne s'affiche pas
**Solution** : Vérifier que `hasSeenIntroOnboarding` est `false`
```swift
print(UserDefaults.standard.bool(forKey: "hasSeenIntroOnboarding"))
```

### L'intro s'affiche à chaque fois
**Cause** : La valeur n'est pas sauvegardée
**Solution** : Vérifier que le bouton "Get Started" ou "Skip" est bien pressé

### Animations ne fonctionnent pas
**Solution** : Vérifier que les animations sont activées dans les paramètres iOS

## 📝 Notes Importantes

1. **L'intro est informatif uniquement** - Pas de saisie de données
2. **Affiché une seule fois** - Stocké dans UserDefaults
3. **Indépendant de l'authentification** - Avant le login
4. **Design responsive** - Fonctionne sur tous les iPhones
5. **Animations fluides** - SwiftUI natif

## 🎯 Prochaines Étapes

### Améliorations Possibles
- [ ] Ajouter des vidéos/GIFs pour illustrer les fonctionnalités
- [ ] Traduire en plusieurs langues
- [ ] Ajouter des analytics pour tracker les pages vues
- [ ] Permettre de revoir l'intro depuis les paramètres
- [ ] Ajouter des animations Lottie

### Analytics Recommandés
```swift
// Page vue
Analytics.logEvent("intro_onboarding_page_viewed", parameters: [
    "page_index": currentPage,
    "page_title": introPages[currentPage].title
])

// Completion
Analytics.logEvent("intro_onboarding_completed")

// Skip
Analytics.logEvent("intro_onboarding_skipped", parameters: [
    "at_page": currentPage
])
```

## 🤝 Support

Pour toute question ou problème :
1. Consulter `INTRO_ONBOARDING_IMPLEMENTATION.md` pour les détails techniques
2. Utiliser `DeveloperSettingsView` pour tester
3. Vérifier les logs dans Xcode Console

---

**Dernière mise à jour** : 10 Novembre 2025  
**Version** : 1.0  
**Plateforme** : iOS 15+
