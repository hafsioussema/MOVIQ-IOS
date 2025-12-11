# Fix : Temps Restant Roulette iOS vs Android

## Problème
Le temps restant pour faire des swipes dans la roulette était différent entre iOS et Android.

### Cause
- **Backend (API)** : Calcule `nextResetTime` basé sur **minuit UTC** du jour suivant
- **Android** : Utilisait correctement le `cooldownInfo` retourné par l'API avec `remainingTimeMs`
- **iOS** : Calculait son propre cooldown jusqu'à **minuit dans le fuseau horaire local** au lieu d'utiliser `nextResetTime` du backend

### Exemple du problème
Si vous êtes en France (UTC+1 en hiver) :
- Backend dit : "Reset à minuit UTC = 01h00 heure française"
- Android affichait : "11h restantes" (correct, basé sur l'API)
- iOS affichait : "12h restantes" (incorrect, calculait jusqu'à minuit heure locale)

## Solution

### Fichiers modifiés
- `MOVIQ-IOS/MOVIQ/ViewModels/Roulette/RouletteViewModel.swift`

### Changements
1. **Ligne 161-178** : Utilisation de `limitStatus.nextResetTime` du backend au lieu de calculer minuit local
   ```swift
   // AVANT
   let calendar = Calendar.current
   var components = calendar.dateComponents([.year, .month, .day], from: now)
   components.day! += 1
   components.hour = 0
   let tomorrow = calendar.date(from: components)
   
   // APRÈS
   let resetTime = limitStatus.nextResetTime // UTC du backend
   let remainingSeconds = Int(resetTime.timeIntervalSince(now))
   ```

2. **Ligne 196-211** : En cas d'erreur, le fallback calcule maintenant jusqu'à minuit UTC
   ```swift
   // AVANT
   let calendar = Calendar.current // Fuseau local
   
   // APRÈS
   let calendar = Calendar(identifier: .gregorian)
   var components = calendar.dateComponents(in: TimeZone(identifier: "UTC")!, from: now)
   ```

## Résultat
Le temps restant affiché dans iOS correspond maintenant exactement à celui d'Android et est synchronisé avec le backend qui réinitialise les swipes à minuit UTC.

## Test
1. Atteignez la limite de 20 swipes
2. Vérifiez que le temps affiché est le même sur iOS et Android
3. Le temps devrait correspondre au nombre d'heures/minutes jusqu'à minuit UTC

## Note technique
Le backend utilise UTC pour éviter les problèmes de fuseaux horaires et de changements d'heure (heure d'été/hiver). Tous les clients doivent se baser sur `nextResetTime` retourné par l'API plutôt que de calculer leur propre temps de réinitialisation.
