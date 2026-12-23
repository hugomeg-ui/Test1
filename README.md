# Life Planner iOS

Application native iPhone de planification de vie avec une direction artistique futuriste, développée en SwiftUI.

## Fonctionnalités

- **Aujourd’hui** : priorités du jour, score d’équilibre, rituels et check-in énergie/humeur.
- **Vision** : intention personnelle et objectifs à long terme avec progression ajustable.
- **Habitudes** : suivi quotidien, série en cours et historique des sept derniers jours.
- **Agenda** : timeline des échéances avec priorités et tâches terminées.
- **Réglages** : profil, rappel quotidien par notification et réinitialisation des données.

Les données sont stockées localement sur l’iPhone avec `UserDefaults` et `Codable`. Aucun compte ni service externe n’est nécessaire. Des données de démonstration sont présentes au premier lancement et peuvent être effacées depuis les réglages.

## Direction artistique

- Fond noir bleuté et cartes en verre dépoli
- Accents néon cyan `#55E6FF` et violet `#A78BFA`
- Anneaux de progression, halos lumineux et animations discrètes
- Navigation native par onglets, pensée pour l’iPhone

## Prérequis

- macOS avec Xcode 15 ou supérieur
- Cible de déploiement iOS 16.0 ou supérieur
- Une équipe de signature Apple uniquement pour installer l’app sur un iPhone physique

## Ouvrir et lancer

1. Ouvrir `LifePlanner.xcodeproj` dans Xcode.
2. Sélectionner un simulateur iPhone ou un appareil connecté.
3. Lancer le scheme partagé **LifePlanner**.

Pour un appareil physique, sélectionner son équipe dans **Signing & Capabilities**. Les notifications doivent être autorisées pour programmer le rappel quotidien.

Build en ligne de commande sur macOS :

```bash
xcodebuild \
  -project LifePlanner.xcodeproj \
  -scheme LifePlanner \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Structure

- `LifePlanner/App` : point d’entrée de l’application
- `LifePlanner/Models` : tâches, objectifs, habitudes et état persistant
- `LifePlanner/Services` : stockage local et notifications
- `LifePlanner/Theme` : couleurs et styles Neon Horizon
- `LifePlanner/Components` : fonds, cartes, anneaux et lignes réutilisables
- `LifePlanner/Views` : écrans et feuilles d’édition
- `.github/workflows/ios-build.yml` : build du simulateur sur macOS à chaque pull request
