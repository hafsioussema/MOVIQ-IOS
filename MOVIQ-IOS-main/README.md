# 🎬 MOVIQ - Application iOS

Application mobile native iOS pour MOVIQ, la plateforme intelligente de cinéma.

---

## 🆕 Dernière Mise à Jour : Onboarding Informatif

Un **onboarding informatif** a été ajouté à l'application. Il présente les fonctionnalités principales lors de la première ouverture.

### 📖 Documentation Onboarding

| Fichier | Description | Pour Qui |
|---------|-------------|----------|
| **[START_HERE.md](START_HERE.md)** ⚡ | Résumé ultra-rapide (1 min) | Tous |
| **[CE_QUI_A_ETE_FAIT.md](CE_QUI_A_ETE_FAIT.md)** | Résumé simple en français | Tous |
| **[RESUME_VISUEL.md](RESUME_VISUEL.md)** | Vue d'ensemble complète | Tous |
| **[INDEX.md](INDEX.md)** | Index de toute la doc | Référence |
| **[GUIDE_ONBOARDING_FR.md](GUIDE_ONBOARDING_FR.md)** | Guide utilisateur complet | Équipe |
| **[README_ONBOARDING.md](README_ONBOARDING.md)** | README technique | Dev |
| **[INTRO_ONBOARDING_IMPLEMENTATION.md](INTRO_ONBOARDING_IMPLEMENTATION.md)** | Doc technique détaillée | Dev |
| **[ARCHITECTURE_VISUELLE.md](ARCHITECTURE_VISUELLE.md)** | Diagrammes ASCII | Dev |
| **[DEMO_ONBOARDING_EXPLAINED.swift](DEMO_ONBOARDING_EXPLAINED.swift)** | Code expliqué | Dev |

### 🚀 Démarrage Rapide

```
1. Lire START_HERE.md (1 min)
2. Lire CE_QUI_A_ETE_FAIT.md (5 min)
3. Tester l'app dans le simulateur
```

---

## 🏗️ Structure du Projet

```
MOVIQ-IOS/
├── MOVIQ/
│   ├── Views/
│   │   ├── Onboarding/
│   │   │   ├── IntroOnboardingView.swift    ✨ NOUVEAU
│   │   │   ├── OnboardingView.swift
│   │   │   └── OnboardingPageView.swift
│   │   ├── DeveloperSettingsView.swift      ✨ NOUVEAU
│   │   ├── SplashView.swift
│   │   ├── LoginView.swift
│   │   └── ...
│   ├── ViewModels/
│   ├── Models/
│   ├── Services/
│   └── Utils/
├── Documentation/ (fichiers .md à la racine)
└── MOVIQ.xcodeproj/
```

---

## 🎯 Fonctionnalités Principales

### Intelligence Artificielle
- 🧠 Recommandations basées sur l'humeur
- 💬 Chatbot intelligent pour le cinéma
- 🎯 Personnalisation avancée

### Reconnaissance Visuelle
- 📷 Identification de films par image
- 🔍 Recherche par screenshot
- ⚡ Résultats instantanés

### Social & Communauté
- 👥 Réseau social de cinéphiles
- ⭐ Reviews et ratings
- 📝 Listes personnalisées
- 🔥 Trending dans le réseau

### Jeux & Divertissement
- 🎮 Quiz multijoueurs
- 🏆 Défis et challenges
- 🎯 Trivia sur le cinéma

---

## 🛠️ Technologies

- **Framework UI:** SwiftUI
- **Minimum iOS:** 15.0
- **Langue:** Swift 5
- **Architecture:** MVVM
- **API Backend:** NestJS (REST)
- **Gestion d'État:** @StateObject, @Published
- **Persistance:** UserDefaults, Keychain
- **Networking:** URLSession, async/await

---

## 🧪 Tests & Debug

### Réinitialiser l'Onboarding
```swift
// Via DeveloperSettingsView
// ou en console:
UserDefaults.standard.set(false, forKey: "hasSeenIntroOnboarding")
```

### Supprimer les Données
```swift
// Supprimer l'app du simulateur
// ou reset via Settings
```

---

## 📱 Flux de l'Application

```
Splash (3s)
    ↓
Intro Onboarding (première fois uniquement)
    ↓
Login / Register
    ↓
User Onboarding (si profil incomplet)
    ↓
Home (App principale)
```

---

## 🎨 Design System

### Couleurs
- **Primary:** Purple (`primaryPurple`)
- **Background:** Black
- **Text:** White / White.opacity(0.85)
- **Accent:** Pink, Blue

### Typographie
- **Titles:** SF Pro Rounded, Bold
- **Body:** SF Pro, Regular
- **Icons:** SF Symbols

---

## 📦 Installation

```bash
# Cloner le repo
git clone [repo-url]
cd MOVIQ-IOS

# Ouvrir dans Xcode
open MOVIQ.xcodeproj

# Compiler et lancer
CMD + R
```

---

## 🔧 Configuration

### Environnements
- **Development:** API locale
- **Staging:** API de staging
- **Production:** API production

Configuration dans `config.swift`

---

## 📊 Statistiques du Projet

| Métrique | Valeur |
|----------|--------|
| **Vues SwiftUI** | 20+ |
| **ViewModels** | 10+ |
| **Services** | 5+ |
| **Lignes de code** | 5,000+ |
| **Documentation** | Complète ✅ |
| **Tests** | À implémenter |

---

## 🚀 Roadmap

### Court Terme
- [x] Onboarding informatif
- [ ] Tests unitaires
- [ ] Tests UI
- [ ] CI/CD

### Moyen Terme
- [ ] Mode hors-ligne
- [ ] Notifications push
- [ ] Deep linking
- [ ] Widgets iOS

### Long Terme
- [ ] Apple Watch app
- [ ] iPad optimisation
- [ ] macOS version
- [ ] tvOS version

---

## 🤝 Contribution

### Pour Contribuer
1. Lire la documentation
2. Créer une branche feature
3. Coder avec les conventions
4. Tester localement
5. Créer une PR

### Conventions
- SwiftUI pour toutes les vues
- MVVM architecture
- Async/await pour networking
- Comments en anglais dans le code
- Documentation en français

---

## 📞 Support

### Documentation
- Voir dossier racine pour tous les .md
- Commencer par `START_HERE.md`

### Contact
- Team MOVIQ
- [email/slack/etc]

---

## 📄 Licence

Propriété de MOVIQ - 2025  
Tous droits réservés

---

## 🎊 Crédits

**Développement iOS:** Équipe MOVIQ  
**Design:** Inspiré par Letterboxd  
**Backend:** NestJS API  

---

**Dernière mise à jour:** 10 Novembre 2025  
**Version:** 1.0  
**Status:** En Développement Actif 🚀
