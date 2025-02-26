# CEHAA - Application de Streaming Musical

![Logo de l'application](assets/images/logo.png) <!-- Insérez votre logo ici -->

## 📱 Présentation

CEHAA est une application mobile de streaming musical développée avec Flutter. Elle offre une expérience utilisateur moderne et intuitive pour découvrir, écouter et partager de la musique.

## ✨ Fonctionnalités Principales

### 🎵 Lecture de Musique
- Streaming audio haute qualité
- Contrôles de lecture (play, pause, suivant, précédent)
- Mode répétition et lecture aléatoire
- Gestion de la file d'attente

<!-- Insérez une capture d'écran du lecteur musical -->
![Interface du lecteur](screenshots/player_screen.png)

### 🎨 Interface Artiste
- Biographie des artistes
- Albums et titres populaires
- Statistiques (nombre de fans, albums)
- Dernières sorties

<!-- Insérez une capture d'écran de la page artiste -->
![Page artiste](screenshots/artist_screen.png)

### 📚 Bibliothèque
- Gestion des playlists
- Albums favoris
- Historique d'écoute
- Recommandations personnalisées

<!-- Insérez une capture d'écran de la bibliothèque -->
![Bibliothèque musicale](screenshots/library_screen.png)

### 🔍 Recherche
- Recherche par titre, artiste ou album
- Filtres de recherche avancés
- Suggestions en temps réel

<!-- Insérez une capture d'écran de la recherche -->
![Interface de recherche](screenshots/search_screen.png)

## 🛠 Architecture du Projet

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## 🚀 Technologies Utilisées

- **Flutter**: Framework UI
- **Dart**: Langage de programmation
- **APIs Musicales**:
  - Deezer API
  - Jamendo API
  - MusicBrainz API
  - Lyrics.ovh API

### APIs Musicales Principales

#### 1. Deezer API
- **URL**: https://api.deezer.com
- **Fonctionnalités**:
  - Recherche de musique, artistes et albums
  - Récupération des détails des artistes
  - Obtention des albums et des pistes
  - Lecture des aperçus audio

#### 2. Jamendo API 
- **URL**: https://api.jamendo.com/v3.0
- **Fonctionnalités**:
  - Accès à la musique libre de droits
  - Recherche de pistes
  - Obtention des radios et playlists
  - Streaming audio complet

### APIs Complémentaires

#### 3. API de Paroles (Lyrics.ovh)
- **URL**: https://api.lyrics.ovh/v1
- **Fonctionnalités**:
  - Récupération des paroles de chansons
  - Synchronisation des paroles avec la musique

#### 4. API de Métadonnées (MusicBrainz)
- **URL**: https://musicbrainz.org/ws/2
- **Fonctionnalités**:
  - Recherche d'artistes
  - Obtention des détails des artistes
  - Informations sur les albums

#### 5. API d'Événements (BandsInTown)
- **Intégration**: Via Deezer
- **Fonctionnalités**:
  - Informations sur les artistes
  - Événements et concerts des artistes

#### 6. API de Streaming (Just Audio)
- **Type**: Bibliothèque Flutter
- **Fonctionnalités**:
  - Lecture audio
  - Gestion de la playlist
  - Contrôles de lecture (pause, suivant, précédent)

## 📥 Installation

1. Clonez le repository :

```bash
git clone https://github.com/votre-username/cehaa.git
```

2. Installez les dépendances :
```bash
flutter pub get
```

3. Lancez l'application :
```bash
flutter run
```

## ⚙️ Configuration

1. Créez un fichier `.env` à la racine du projet
2. Ajoutez vos clés d'API :
```env
DEEZER_API_KEY=votre_cle_deezer
JAMENDO_CLIENT_ID=votre_client_id_jamendo
```

## 📱 Captures d'écran

### Page d'accueil
<!-- Insérez une capture d'écran de la page d'accueil -->
![Page d'accueil](screenshots/home_screen.png)

### Découverte
<!-- Insérez une capture d'écran de la page découverte -->
![Page découverte](screenshots/discover_screen.png)

### Profil
<!-- Insérez une capture d'écran du profil -->
![Page profil](screenshots/profile_screen.png)

## 🤝 Contribution

Les contributions sont les bienvenues ! N'hésitez pas à :
1. Fork le projet
2. Créer une branche pour votre fonctionnalité
3. Commiter vos changements
4. Pousser vers la branche
5. Ouvrir une Pull Request

## 📄 Licence

Ce projet est sous licence MIT - voir le fichier [LICENSE.md](LICENSE.md) pour plus de détails.

## 👥 Auteurs

- **Votre Nom** - *Développement initial* - [Votre GitHub](https://github.com/votre-username)

## 🙏 Remerciements

- Flutter team pour le framework
- Les différentes APIs utilisées
- La communauté Flutter pour son support

---

⭐️ Si vous aimez ce projet, n'hésitez pas à mettre une étoile !
