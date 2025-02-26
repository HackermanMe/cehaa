Pour créer une application de lecteur musical complet avec synchronisation des paroles, vous pouvez combiner plusieurs APIs gratuites et complémentaires :

### Pour l'accès au catalogue musical et les métadonnées

• **Spotify Web API**  
L'API de Spotify est gratuite et permet d’accéder à un vaste catalogue (recherche de titres, artistes, albums, etc.). Notez toutefois que pour le streaming intégral, Spotify limite généralement l’accès aux extraits (30 secondes) et nécessite un compte Premium via le Web Playback SDK.  
citeturn0search13

• **Deezer API**  
Deezer propose également une API gratuite qui offre accès aux données musicales et permet d’interagir avec leur lecteur. Elle est souvent plus simple à intégrer via des requêtes HTTP simples, même si, comme Spotify, l’accès au streaming complet peut être soumis à certaines conditions.  
citeturn0search0

• **Jamendo API**  
Si vous souhaitez diffuser des morceaux en intégralité de façon légale, l’API Jamendo est une excellente option. Elle donne accès à de la musique sous licence Creative Commons, idéale pour les applications non commerciales ou pour un catalogue alternatif.  
[Documentation Jamendo](https://developer.jamendo.com/v3.0) 

• **SoundCloud API**  
Bien que l’enregistrement de nouvelles applications soit parfois restreint, la SoundCloud API reste une option intéressante pour accéder à des titres d’artistes indépendants et offrir du streaming, dans la mesure des droits accordés par chaque artiste.  
[Documentation SoundCloud](https://developers.soundcloud.com/)

### Pour la synchronisation des paroles

• **lyrics.ovh API**  
Comme vous le connaissez déjà, cette API simple permet de récupérer gratuitement les paroles d’un morceau via une requête REST.  
[https://api.lyrics.ovh/v1](https://api.lyrics.ovh/v1)

• **Genius API**  
L’API de Genius propose une très riche base de données de paroles et d’annotations. Bien qu’elle nécessite une inscription et la gestion d’un token d’accès, elle peut enrichir l’expérience utilisateur en fournissant des paroles accompagnées d’explications et d’annotations.  
[Documentation Genius](https://docs.genius.com/)

• **Vagalume API**  
Pour une alternative totalement gratuite (notamment pour la musique en portugais et en espagnol), l’API Vagalume offre également l’accès aux paroles et parfois des informations complémentaires sur les morceaux.  
[Site Vagalume](https://api.vagalume.com.br/)

### Points complémentaires

• Pensez à bien vérifier les limitations d’usage (quotas, conditions commerciales, etc.) de chaque API.  
• Selon vos besoins de streaming "de bout en bout", l’association de l’API Jamendo (pour le streaming complet de titres libres) avec l’API de métadonnées de Spotify ou Deezer peut constituer une solution hybride intéressante.

En combinant ces APIs, vous pouvez offrir à vos utilisateurs une expérience riche : accès à un vaste catalogue de musique, lecture en streaming (en respectant les licences) et synchronisation dynamique des paroles pour un karaoké ou une lecture assistée.  
