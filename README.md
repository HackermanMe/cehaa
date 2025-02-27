# CEHAA - Application de Streaming Musical

<div style="display: flex; justify-content: space-between; margin-bottom: 20px">
    <img src="assets/photo_3_2025-02-27_11-23-26.jpg" width="45%" alt="Login" />
    <img src="assets/photo_9_2025-02-27_11-23-26.jpg" width="45%" alt="Register" />
</div>

## 📱 Présentation

CEHAA est une application mobile de streaming musical développée avec Flutter. Elle offre une expérience utilisateur moderne et intuitive pour découvrir, écouter et partager de la musique.

## ✨ Fonctionnalités Principales

### 🎵 Lecture de Musique
- Streaming audio haute qualité
- Contrôles de lecture (play, pause, suivant, précédent)
- Mode répétition et lecture aléatoire
- Gestion de la file d'attente

<div style="display: flex; justify-content: space-between; margin: 20px 0">
    <img src="assets/photo_1_2025-02-27_11-23-26.jpg" width="45%" alt="Player" />
    <img src="assets/photo_14_2025-02-27_11-23-26.jpg" width="45%" alt="Lyrics" />
</div>

### 🎨 Interface Artiste
- Biographie des artistes
- Albums et titres populaires
- Statistiques (nombre de fans, albums)
- Dernières sorties

<div style="text-align: center; margin: 20px 0">
    <img src="assets/photo_5_2025-02-27_11-23-26.jpg" width="60%" alt="Page artiste" />
</div>

### 📚 Bibliothèque
- Gestion des playlists
- Albums favoris
- Historique d'écoute
- Recommandations personnalisées

<div style="text-align: center; margin: 20px 0">
    <img src="assets/photo_8_2025-02-27_11-23-26.jpg" width="60%" alt="Bibliothèque musicale de l'album" />
</div>

### 🔍 Recherche
- Recherche par titre, artiste ou album
- Filtres de recherche avancés
- Suggestions en temps réel

<div style="display: flex; flex-wrap: wrap; justify-content: space-between; margin: 20px 0">
    <img src="assets/photo_6_2025-02-27_11-23-26.jpg" width="30%" alt="Interface de recherche 1" />
    <img src="assets/photo_7_2025-02-27_11-23-26.jpg" width="30%" alt="Interface de recherche 2" />
    <img src="assets/photo_11_2025-02-27_11-23-26.jpg" width="30%" alt="Interface de recherche 3" />
</div>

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
-**Prérequis**:
- Créer un compte sur Deezer Developer(https://developers.deezer.com/login)
- Accéder à l'API(https://developers.deezer.com/api)
- Créer une application et obtenir une clé API (optionnel)
- **URL**: https://api.deezer.com
- **Fonctionnalités**:
  - Recherche de musique, artistes et albums
  - Récupération des détails des artistes
  - Obtention des albums et des pistes
  - Lecture des aperçus audio

#### 2. Jamendo API
- **documentation**: https://developer.jamendo.com/v3.0/docs
- **URL**: https://api.jamendo.com/v3.0
- **Fonctionnalités**:
  - Accès à la musique libre de droits
  - Recherche de pistes
  - Obtention des radios et playlists
  - Streaming audio complet

### APIs Complémentaires

#### 3. API de Paroles (Lyrics.ovh)
- **documentation**: http://docs.lyricsovh.apiary.io/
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
git clone https://gitlab.com/HackermanMe1/cehaa.git
```

2. Installez les dépendances :
```bash
flutter pub get
```

3. Lancez l'application :
```bash
flutter run
```

## ⚙️ Configuration (bonne pratique)

1. Créez un fichier `.env` à la racine du projet
2. Ajoutez vos clés d'API :
```env
DEEZER_API_KEY=votre_cle_deezer
JAMENDO_CLIENT_ID=votre_client_id_jamendo
```

## 📱 Captures d'écran

### Page d'accueil
<!-- Insérez une capture d'écran de la page d'accueil -->
<img src="assets/photo_16_2025-02-27_11-23-26.jpg" width="300" alt="Page d'accueil">

### Profil
<!-- Insérez une capture d'écran du profil -->
<img src="assets/photo_12_2025-02-27_11-23-26.jpg" width="300" alt="Page profil">

### Autres pages
<!-- Insérez une capture d'écran de la page découverte -->
<div style="display: flex; flex-wrap: wrap; gap: 10px;">
    <img src="assets/photo_10_2025-02-27_11-23-26.jpg" width="250" alt="Autres pages">
    <img src="assets/photo_13_2025-02-27_11-23-26.jpg" width="250" alt="Autres pages">
    <img src="assets/photo_15_2025-02-27_11-23-26.jpg" width="250" alt="Autres pages">
    <img src="assets/photo_17_2025-02-27_11-23-26.jpg" width="250" alt="Autres pages">
    <img src="assets/photo_18_2025-02-27_11-23-26.jpg" width="250" alt="Autres pages">
    <img src="assets/photo_19_2025-02-27_11-23-26.jpg" width="250" alt="Autres pages">
</div>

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

- **Giles Junior BANKA** - *Développement initial* - (https://github.com/HackermanMe)

## 🙏 Remerciements

- **M. ASSOU Yao Mokpokpo** - *Formateur*
- Flutter team pour le framework
- Les différentes APIs utilisées
- La communauté Flutter pour son support
- La communauté Deezer pour leur API
- La communauté Jamendo pour leur API
- La communauté MusicBrainz pour leur API
- La communauté Lyrics.ovh pour leur API

---

⭐️ Si vous aimez ce projet, n'hésitez pas à mettre une étoile !