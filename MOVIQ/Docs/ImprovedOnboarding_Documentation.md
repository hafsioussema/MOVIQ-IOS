# 📋 Tutorial Onboarding Amélioré - Documentation

## 🎯 Objectif
Transformer l'onboarding post-login en un **tutorial efficace de collecte de données** pour personnaliser l'expérience utilisateur MOVIQ.

---

## ✨ Fonctionnalités Principales

### 📊 **Progression claire**
- Barre de progression visuelle en haut
- Indicateur "Step X of 4"
- Navigation intuitive (Back/Next/Skip/Finish)

### 🔄 **4 Étapes de collecte de données**

#### **Step 1: Informations Personnelles** 🧑
**Données collectées:**
- Date de naissance (obligatoire, minimum 13 ans)
- Genre (Male/Female/Other/Prefer not to say)

**Validation:**
- Vérification de l'âge minimum
- Affichage d'erreur si l'utilisateur est trop jeune

---

#### **Step 2: Préférences de Films** 🎬
**Données collectées:**
- Genres favoris (multi-sélection, minimum 1)
  - Action, Comedy, Drama, Horror, Sci-Fi, Romance, Thriller, Animation
- Fréquence de visionnage (Daily/Weekly/Monthly/Rarely)

**UI:**
- Grille de boutons sélectionnables avec icônes
- État visuel clair (sélectionné/non-sélectionné)
- Validation: au moins 1 genre requis

---

#### **Step 3: Langue et Localisation** 🌍
**Données collectées:**
- Pays (optionnel)
- Langues préférées (multi-sélection)
  - English, French, Spanish, German, Arabic, Chinese

**Utilité:**
- Personnalisation du contenu
- Recommandations localisées
- Cette étape peut être skippée

---

#### **Step 4: Profil Complet** 👤
**Données collectées:**
- Photo de profil (optionnel, placeholder présent)
- Bio/Description (optionnel, 100 caractères max)
- Affichage du username

**État:**
- Cette étape peut être skippée
- Bouton "Finish" pour compléter l'onboarding

---

## 🎨 Design & UX

### **Navigation**
```
┌─────────────────────────────────────┐
│     Progress Bar: ████░░░░  50%     │
│         Step 2 of 4                 │
├─────────────────────────────────────┤
│                                     │
│      [Contenu de l'étape]          │
│                                     │
├─────────────────────────────────────┤
│  [Back]         [Skip]      [Next]  │
└─────────────────────────────────────┘
```

### **Boutons intelligents**
- **Back**: Apparaît à partir de Step 2
- **Skip**: Disponible sur Steps 2, 3, et 4
- **Next/Finish**: Change selon l'étape
- Désactivé si validation échoue

### **Background**
- Vidéo "background_video" avec overlay sombre
- Cohérent avec Login/Register
- Overlay noir semi-transparent pour lisibilité

---

## 🔧 Architecture Technique

### **Fichiers créés**
1. `ImprovedOnboardingView.swift` - Vue principale
2. `ImprovedOnboardingViewModel.swift` - Logique et gestion d'état

### **Composants réutilisables**
- `GenreButton` - Bouton de sélection de genre avec icône
- `LanguageButton` - Bouton de sélection de langue

### **Enums**
- `MovieGenre` - Genres avec icônes SF Symbols associées

---

## 📡 API Integration

### **Endpoint**
```
PUT /user/onboarding
```

### **Payload envoyé**
```json
{
  "username": "string",
  "dateOfBirth": "ISO8601 date",
  "gender": "string",
  "favoriteGenres": ["Action", "Comedy"],
  "watchFrequency": "Weekly",
  "country": "France",
  "preferredLanguages": ["English", "French"],
  "bio": "optional string",
  "hasCompletedSetup": true
}
```

### **Headers**
```
Authorization: Bearer <token>
Content-Type: application/json
```

---

## 🔄 Flux de Navigation

```
Splash (3s)
    ↓
IntroOnboarding (première installation)
    ↓
Login
    ↓
hasCompletedSetup = false?
    ↓
ImprovedOnboarding (4 steps)
    ↓ [Save Data]
    ↓
MainView (Home)
```

---

## ✅ Validation par Étape

| Étape | Champs Obligatoires | Peut Skip? |
|-------|-------------------|-----------|
| 1 - Personal Info | Date de naissance, Genre | ❌ Non |
| 2 - Movie Prefs | Au moins 1 genre | ✅ Oui |
| 3 - Language | Aucun | ✅ Oui |
| 4 - Profile | Aucun | ✅ Oui |

---

## 🎯 Avantages vs Ancien Onboarding

### **Ancien (OnboardingView.swift)**
- ❌ Une seule page avec tous les champs
- ❌ Interface encombrée
- ❌ Pas de progression claire
- ❌ Peu de données collectées

### **Nouveau (ImprovedOnboardingView.swift)**
- ✅ 4 étapes claires et organisées
- ✅ Barre de progression visuelle
- ✅ Navigation intuitive avec Back/Skip
- ✅ Plus de données personnalisées (genres, langues, fréquence)
- ✅ UX moderne et fluide
- ✅ Validation en temps réel
- ✅ Design cohérent avec le reste de l'app

---

## 📱 Captures d'écran Conceptuelles

### Step 1 - Personal Info
```
┌──────────────────────────┐
│   Progress: 25%          │
│   Step 1 of 4            │
│                          │
│   👤 Personal Info       │
│   Tell us about you      │
│                          │
│   Date of Birth *        │
│   [DatePicker]           │
│                          │
│   Gender *               │
│   [Male][Female][Other]  │
│                          │
│         [Next →]         │
└──────────────────────────┘
```

### Step 2 - Movie Preferences
```
┌──────────────────────────┐
│   Progress: 50%          │
│   Step 2 of 4            │
│                          │
│   🎬 Movie Preferences   │
│   What do you love?      │
│                          │
│   Genres * (Select)      │
│   [⚡Action][😊Comedy]   │
│   [🎭Drama][🌙Horror]    │
│                          │
│   Watch Frequency        │
│   [Daily|Weekly|...]     │
│                          │
│ [←Back] [Skip] [Next →] │
└──────────────────────────┘
```

---

## 🚀 Prochaines Améliorations Possibles

1. **Photo de profil fonctionnelle**
   - Intégration PHPickerViewController
   - Upload vers serveur
   - Crop/redimensionnement

2. **Recommandations en temps réel**
   - Prévisualisation des films suggérés
   - Basée sur les genres sélectionnés

3. **Animations entre étapes**
   - Transitions fluides
   - Feedback visuel lors de la sauvegarde

4. **Mode hors ligne**
   - Sauvegarde locale temporaire
   - Synchronisation différée

5. **Analytics**
   - Tracking du temps par étape
   - Taux d'abandon par étape
   - Genres les plus populaires

---

## 🔗 Fichiers Modifiés

### Nouveaux fichiers
- ✅ `/Views/Onboarding/ImprovedOnboardingView.swift`
- ✅ `/ViewModels/ImprovedOnboardingViewModel.swift`

### Fichiers modifiés
- ✅ `/Views/SplashView.swift` - Utilise ImprovedOnboardingView

### Fichiers conservés (inchangés)
- `/Views/Onboarding/OnboardingView.swift` - Ancien onboarding
- `/Views/Onboarding/IntroOnboardingView.swift` - Intro première installation

---

## 📝 Notes d'Implémentation

- **Token JWT**: Récupéré depuis UserDefaults avec clé "authToken"
- **Error Handling**: Alert affichée en cas d'échec
- **Date Format**: ISO8601 pour l'API
- **State Management**: @Published properties avec @MainActor
- **Memory Management**: Proper cleanup dans onDisappear

---

## ✨ Compilation

**Status:** ✅ **0 erreurs de compilation**

Toutes les dépendances sont correctement importées et le code compile sans erreur.

---

*Documentation créée le 10 novembre 2025*
