# Script d'enregistrement des voix Yobbu

Ce document liste **tout ce qu'il faut enregistrer** pour que Yobbu parle (exigences EF-ACC-01 et EF-ACC-08). Il est fait pour Sokhna Mame Fatim et la personne qui prêtera sa voix.

## Comment enregistrer

- Une voix **chaleureuse et posée**, de quelqu'un que nos clients ont envie d'écouter (une voix de Dakar, au wolof courant, pas trop littéraire).
- Un endroit **calme** (une chambre avec des rideaux, téléphone à 20 cm de la bouche). Un téléphone récent suffit, avec une application d'enregistrement en .m4a.
- **Une phrase = un fichier**, nommé exactement comme dans la colonne « Fichier ». Laisser une demi-seconde de silence avant et après.
- Mono, 64 kbit/s : chaque fichier pèse environ 20 Ko, l'ensemble moins de 3 Mo (ENF-24).
- Ranger les fichiers dans `packages/yobbu_i18n/assets/audio/wo/` (wolof) et `.../fr/` (français) ; les nombres dans le sous-dossier `nombres/`.
- Les phrases en wolof ci-dessous sont une **première proposition** : dites-les comme on les dit vraiment, et corrigez le texte en conséquence. Le mot juste compte plus que la traduction exacte.

## 1. Les consignes des écrans

| Fichier | Quand on l'entend | Wolof (à dire naturellement) | Français |
| --- | --- | --- | --- |
| `bienvenue.m4a` | Premier lancement | Dalal ak jàmm ci Yobbu. Bësal ci nopp bu mag bi ngir déglu, walla ci bët bi ngir jàng. | Bienvenue sur Yobbu. Appuyez sur la grande oreille pour écouter, ou sur l'œil pour lire. |
| `entrerNumero.m4a` | Écran du numéro | Bindal sa nimero telefon, te bësal ci butoŋ bu wert bi. | Tapez votre numéro de téléphone, puis appuyez sur le bouton vert. |
| `entrerCode.m4a` | Écran du code SMS | Dinañu la yónne kood ci SMS. Dafay bind boppam. | Vous allez recevoir un code par SMS. Il se remplit tout seul. |
| `accueil.m4a` | Accueil (moto / repas) | Bu nga bëggee moto, bësal ci moto bi. Bu nga bëggee lekk, bësal ci ndab li. | Pour une moto, appuyez sur la moto. Pour un repas, appuyez sur l'assiette. |
| `choisirDestination.m4a` | Choisir où aller | Tannal fu ngay dem : laal kart bi, walla benn ci say barab. | Choisissez où vous allez : touchez la carte, ou un de vos lieux. |
| `confirmerPrix.m4a` | Le prix est affiché | Njëg gi a ngi nii. Bësal ci wert bi ngir woo moto, ci xonq bi ngir neenal. | Voici le prix. Appuyez sur le vert pour commander, sur le rouge pour annuler. |
| `recherche.m4a` | On cherche un chauffeur | Ñu ngi seet dawalkat bu la jege. Xaaral tuuti. | Nous cherchons un chauffeur près de vous. Patientez un instant. |
| `chauffeurEnRoute.m4a` | Un chauffeur a accepté | Dawalkat nangu na. Mu ngi ñëw. Mën nga ko woo ak butoŋ bu wert bi. | Un chauffeur a accepté. Il arrive. Vous pouvez l'appeler avec le bouton vert. |
| `chauffeurArrive.m4a` | Le chauffeur est là | Sa dawalkat agsi na. | Votre chauffeur est arrivé. |
| `courseTerminee.m4a` | Fin de course | Agsi nga. Jërëjëf ci li nga tànn Yobbu. | Vous êtes arrivé. Merci d'avoir choisi Yobbu. |
| `aucunChauffeur.m4a` | Personne de libre | Amul dawalkat bu wàcc léegi. Jéemaatal, walla woo Yobbu. | Aucun chauffeur n'est libre pour le moment. Réessayez, ou appelez Yobbu. |
| `nouvelleOffre.m4a` | Partenaire : nouvelle course | Yoon wu bees. Déglul njëg gi, te bësal ci wert bi ngir nangu. | Nouvelle course. Écoutez le prix, puis appuyez sur le vert pour accepter. |
| `offreAcceptee.m4a` | Partenaire : course acceptée | Nangu nga yoon wi. Demal jëli kiliyaan bi. | Course acceptée. Allez chercher le client. |
| `prix.m4a` | Avant chaque montant | Njëg gi mooy | Le prix est de |

## 2. Les nombres, pour annoncer les prix

Les prix Yobbu sont arrondis aux 50 FCFA. L'application assemble les morceaux : 12 750 FCFA = `n_12` + `mille` + `n_700` + `n_50` + `fcfa`.

| Fichiers | Ce qu'on dit | Nombre de fichiers |
| --- | --- | --- |
| `n_1.m4a` à `n_99.m4a` | les nombres de 1 à 99 (le nombre de milliers) | 99 |
| `n_100.m4a`, `n_200.m4a` … `n_900.m4a` | les centaines | 9 |
| `n_50.m4a` | cinquante | 1 |
| `mille.m4a` | mille | 1 |
| `fcfa.m4a` | francs CFA (ou « dërëm », voir ci-dessous) | 1 |

**À décider avec les premiers testeurs** : en wolof, beaucoup de gens comptent l'argent en *dërëm* (1 dërëm = 5 FCFA ; 1 000 FCFA = « ñaari téeméeri dërëm »). Si c'est plus clair pour nos clients, on enregistre les nombres sous leur forme en dërëm. L'application ne change pas : seule la voix change. Faire écouter les deux versions à 5 personnes et garder celle qu'elles comprennent le mieux.

## 3. Le son de l'application partenaire

| Fichier | Rôle |
| --- | --- |
| `sonnerie.m4a` (dans `assets/audio/`) | Son court et reconnaissable (1 à 2 secondes) qui annonce une nouvelle course, même téléphone dans la poche |

## Total

Environ **125 fichiers par langue** (14 consignes + 111 nombres), plus la sonnerie. Compter une demi-journée d'enregistrement par langue, et une heure de vérification à l'écoute.
