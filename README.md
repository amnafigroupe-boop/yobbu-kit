# Kit de démarrage Yobbu

Bienvenue Serigne Khassim et Sokhna Astou. Ce dossier est le **point de départ du code de Yobbu**. Vous ne partez pas d'une page blanche : la base de données complète, la logique des courses, deux fonctions serveur et les premiers écrans des deux applications sont déjà écrits.

> Ce kit suit le \\\\\\\*Guide de développement\\\\\\\* et la \\\\\\\*Spécification des exigences\\\\\\\*. Les numéros comme `EF-TRA-03` ou `EF-ACC-06` renvoient à la spécification.

\\\\\\\*juste pour tester \\\\\\\*

## Yobbu pour tous : la règle qui guide tout le code

Près de 4 personnes sur 10 au Sénégal ne savent pas lire, et ce sont des clients que nous voulons servir en premier. **Chaque écran doit se comprendre par la voix, l'image et la couleur, sans lire un mot** (exigences EF-ACC-01 à 12). Concrètement, dans ce kit :

|Besoin|Ce qui est déjà en place|Où|
|-|-|-|
|Entendre au lieu de lire|Bouton haut-parleur sur chaque écran ; consignes enregistrées en wolof et en français ; mode « Je préfère écouter » choisi au premier lancement|`BoutonHautParleur`, `VoixService`, `Consigne`, écran `choix\\\\\\\_mode.dart`|
|Comprendre les prix|Montant en très gros chiffres + annoncé à voix haute, morceau par morceau|`MontantAffiche`, `clipsMontant()`|
|Ne rien taper|Connexion par code SMS qui se remplit seul ; départ par GPS ; arrivée par lieu favori (icône) ou carte|`connexion.dart`, `mes\\\\\\\_lieux()`, `PastilleLieu`|
|Couleurs qui ont un sens|Rouge à gauche = annuler, vert à droite = valider, partout|`BarreValiderAnnuler`, `Couleurs.valider / annuler`|
|Parler à quelqu'un|Bouton vert « Appeler » : chauffeur, client ou service Yobbu|`BoutonAppeler`, `telephone\\\\\\\_client()`|
|Commander pour quelqu'un|Un agent (appel, vocal WhatsApp) ou un relais de quartier commande au nom du client, qui reçoit un SMS avec le prix|`creer\\\\\\\_course\\\\\\\_pour()`, fonction serveur `creer\\\\\\\_course\\\\\\\_assistee`|
|Partenaires qui ne lisent pas|Offre en plein écran avec sonnerie, voix et prix ; Accepter / Refuser sur une moitié d'écran chacun|`offre.dart`|
|Vocaux entre client et chauffeur|Base prête (table, règles d'accès, stockage) ; l'écran viendra après le lancement|`messages\\\\\\\_vocaux`, `envoyer\\\\\\\_vocal()`|

**À faire hors du code** : enregistrer les voix. Tout est listé dans [`docs/script\\\\\\\_enregistrement\\\\\\\_voix.md`](docs/script_enregistrement_voix.md) (environ 125 fichiers par langue, une demi-journée chacune). Tant qu'un fichier manque, l'application reste silencieuse à cet endroit, sans planter.

## Ce qui est déjà fait, et ce qui a été vérifié

|Partie|État|Vérifié ?|
|-|-|-|
|Base de données : 21 tables, statuts, index|Prête|✅ Testée sur PostgreSQL 16 + PostGIS|
|Règles d'accès (RLS) sur toutes les tables|Prêtes|✅ Testées (un client ne voit pas les courses des autres, ne peut pas changer un prix ni son rôle)|
|Logique des courses : prix, attribution, refus, acceptation, statuts, annulation, commission, notes|Prête|✅ 27 vérifications passent (`supabase/tests/scenario\\\\\\\_course.sql`)|
|Yobbu pour tous : commande assistée (agent, relais), commission des relais, vocaux, préférences, lieux avec icône|Prête|✅ 26 vérifications passent (`supabase/tests/scenario\\\\\\\_yobbu\\\\\\\_pour\\\\\\\_tous.sql`)|
|Fonctions serveur `estimer\\\\\\\_course`, `creer\\\\\\\_course`, `creer\\\\\\\_course\\\\\\\_assistee`|Prêtes|✅ Typage vérifié avec Deno, 5 tests passent|
|Fonction serveur `webhook\\\\\\\_paiement`|Squelette (sprint 8)|Typage vérifié|
|Socle Flutter : couleurs, thème, composants accessibles, textes et consignes FR/wolof, voix, services|Écrit, avec tests|⚠️ **Pas encore compilé** : à vérifier à l'étape 5|
|App client : connexion SMS, choix écouter/lire, accueil en images, commande sans saisie, suivi parlé|Écrite|⚠️ **Pas encore compilée**|
|App partenaire : connexion, inscription en images, en ligne, offre plein écran parlée, course|Écrite|⚠️ **Pas encore compilée**|
|Voix enregistrées|À enregistrer|Voir `docs/script\\\\\\\_enregistrement\\\\\\\_voix.md`|
|Vérifications automatiques sur GitHub|Prêtes|Se lancent au premier envoi de code|

Le code Flutter a été écrit avec soin mais n'a pas pu être compilé là où il a été préparé. Attendez-vous à quelques petites corrections au premier `flutter analyze` : c'est normal, et c'est la première tâche du sprint 1.

## Organisation des dossiers

```text
yobbu-kit/
  apps/
    client/          application client (Flutter)
    partenaire/      application chauffeur et livreur (Flutter)
  packages/
    yobbu\\\\\\\_core/      connexion au serveur, modèles, services (partagé)
    yobbu\\\\\\\_ui/        couleurs, thème, gros boutons, haut-parleur, appel (partagé)
    yobbu\\\\\\\_i18n/      textes, consignes vocales et fichiers audio FR/wolof (partagé)
  supabase/
    config.toml      réglages de Supabase en local
    migrations/      la base de données, en 5 fichiers numérotés (0005 = Yobbu pour tous)
    functions/       fonctions serveur (TypeScript / Deno)
    seed.sql         données de test (zone d'exemple, prix, restaurants)
    tests/           scénarios de test (course complète, Yobbu pour tous)
  docs/              script d'enregistrement des voix
  .github/workflows/ vérifications automatiques
```

## Mise en route, étape par étape

### Étape 1 — Installer les outils (chacun sur son ordinateur, une demi-journée)

1. **Git** : https://git-scm.com
2. **Visual Studio Code** avec les extensions *Flutter*, *Dart* et *Deno*.
3. **Flutter** (version stable) : suivre https://docs.flutter.dev/get-started/install, puis lancer `flutter doctor` jusqu'à ce que tout soit vert.
4. **Android Studio** (pour l'émulateur Android et le SDK Android).
5. **Docker Desktop** (Supabase en local en a besoin) : https://www.docker.com/products/docker-desktop
6. **Supabase CLI** : https://supabase.com/docs/guides/local-development/cli/getting-started
7. **Deno** (pour les fonctions serveur) : https://deno.com

Vérification : `flutter --version`, `supabase --version`, `deno --version` et `docker ps` répondent sans erreur.

### Étape 2 — Créer le dépôt GitHub (Serigne Khassim, 30 minutes)

```bash
cd yobbu-kit
git init
git add .
git commit -m "chore: kit de démarrage Yobbu"
git branch -M main
git remote add origin https://github.com/<votre-compte>/yobbu.git
git push -u origin main
git checkout -b develop \\\\\\\&\\\\\\\& git push -u origin develop
```

Puis sur GitHub : inviter Sokhna Astou, et dans *Settings › Branches*, protéger `main` et `develop` (fusion seulement par demande de fusion relue).

### Étape 3 — Lancer la base de données en local (15 minutes)

```bash
supabase start          # le premier lancement télécharge les images Docker
```

La commande affiche l'**API URL**, l'**anon key** et l'adresse du **Studio** (http://127.0.0.1:54323) : gardez-les. Les migrations et les données de test sont appliquées automatiquement.

Lancer les scénarios de test. Sous Windows, le plus simple est de passer par le conteneur de la base, qui a déjà `psql` :

```bash
docker exec -i supabase\\\\\\\_db\\\\\\\_yobbu-kit psql -U postgres -v ON\\\\\\\_ERROR\\\\\\\_STOP=1 < supabase/tests/scenario\\\\\\\_course.sql
docker exec -i supabase\\\\\\\_db\\\\\\\_yobbu-kit psql -U postgres -v ON\\\\\\\_ERROR\\\\\\\_STOP=1 < supabase/tests/scenario\\\\\\\_yobbu\\\\\\\_pour\\\\\\\_tous.sql
```

Vous devez lire une liste de lignes `OK : …` puis `>>> Tous les tests sont passés.` Si `psql` est installé sur votre ordinateur, vous pouvez aussi lancer : `psql "postgresql://postgres:postgres@127.0.0.1:54322/postgres" -v ON\\\\\\\_ERROR\\\\\\\_STOP=1 -f supabase/tests/scenario\\\\\\\_course.sql`.

Pour tout remettre à zéro : `supabase db reset`.

### Étape 4 — Lancer les fonctions serveur (10 minutes)

```bash
supabase functions serve
```

Laissez ce terminal ouvert. Sans serveur de calcul d'itinéraire, la distance est estimée (vol d'oiseau × 1,3, 20 km/h). Pour un calcul réel plus tard : variable `OSRM\\\\\\\_URL`.

### Étape 5 — Lancer les applications (Sokhna Astou, 1 heure)

```bash
cd packages/yobbu\\\\\\\_i18n \\\\\\\&\\\\\\\& flutter pub get \\\\\\\&\\\\\\\& flutter test \\\\\\\&\\\\\\\& cd ../..
cd packages/yobbu\\\\\\\_ui \\\\\\\&\\\\\\\& flutter pub get \\\\\\\&\\\\\\\& flutter test \\\\\\\&\\\\\\\& cd ../..
cd packages/yobbu\\\\\\\_core \\\\\\\&\\\\\\\& flutter pub get \\\\\\\&\\\\\\\& flutter test \\\\\\\&\\\\\\\& cd ../..
cd apps/client
flutter create . --org sn.yobbu --project-name yobbu\\\\\\\_client --platforms android,ios   # crée les dossiers android/ et ios/
flutter pub get
flutter analyze          # corriger ce qui est signalé
flutter run --dart-define=SUPABASE\\\\\\\_URL=http://10.0.2.2:54321 --dart-define=SUPABASE\\\\\\\_ANON\\\\\\\_KEY=<anon key de l'étape 3> --dart-define=TELEPHONE\\\\\\\_AIDE=+221XXXXXXXXX
```

Même chose pour `apps/partenaire` avec `--project-name yobbu\\\\\\\_partenaire`.

> `10.0.2.2` est l'adresse de votre ordinateur vue depuis l'émulateur Android. Sur un vrai téléphone branché en USB, utilisez l'adresse IP de l'ordinateur sur le Wi-Fi.

**Permissions à ajouter** dans `android/app/src/main/AndroidManifest.xml` (après `flutter create`) :

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS\\\\\\\_FINE\\\\\\\_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS\\\\\\\_COARSE\\\\\\\_LOCATION"/>
```

Pour iOS, dans `ios/Runner/Info.plist` : `NSLocationWhenInUseUsageDescription` avec une phrase comme « Yobbu utilise votre position pour trouver un chauffeur près de vous. »

**Connexion en local** : les numéros `77 111 11 11`, `77 222 22 22` et `77 777 77 77` reçoivent toujours le code `123456` (voir `supabase/config.toml`), sans vrai SMS.

**Le code SMS se remplit tout seul** sur Android grâce à `AutofillHints.oneTimeCode` ; pour que ça marche aussi avec les vrais SMS, le message du fournisseur doit contenir le code sur une ligne courte (`Yobbu : votre code est 123456`).

### Étape 6 — Votre première course de bout en bout

1. Ouvrir l'app partenaire avec le numéro `77 222 22 22`, toucher la moto, entrer une plaque.
2. Dans le Studio (http://127.0.0.1:54323), table `partenaires` : passer `statut\\\\\\\_validation` à `valide`.
3. Dans l'app partenaire : toucher le gros bouton rouge, il devient **vert (en ligne)**. Placer l'émulateur dans la zone d'exemple (Médina / Plateau) grâce aux réglages de position de l'émulateur.
4. Sur un deuxième émulateur, ouvrir l'app client avec `77 111 11 11`, choisir **Wolof** puis **« Je préfère écouter »**, toucher la moto, toucher la carte, puis le **vert**.
5. L'offre apparaît en plein écran chez le partenaire : toucher le **vert**, puis « Je suis arrivé », « Client à bord », « Terminer ».

Quand cette course passe, **le jalon J2 est presque atteint**.

### Étape 7 — Tester une commande assistée (relais de quartier)

1. Créer le compte du relais : se connecter une fois à l'app client avec `77 777 77 77`, puis dans le Studio, table `relais`, ajouter une ligne avec ce `profil\\\\\\\_id`, la zone d'exemple et `nom\\\\\\\_point = Boutique test`.
2. Appeler la fonction serveur au nom du relais (jeton de connexion du relais dans `Authorization`) :

```bash
   curl -X POST http://127.0.0.1:54321/functions/v1/creer\\\\\\\_course\\\\\\\_assistee \\\\\\\\
     -H "Authorization: Bearer <jeton du relais>" -H "Content-Type: application/json" \\\\\\\\
     -d '{"telephone":"77 123 45 67","depart":{"lon":-17.445,"lat":14.680},"arrivee":{"lon":-17.430,"lat":14.695}}'
   ```

3. Le client `+221771234567` est créé s'il n'existait pas, la course part avec le canal `relais`, et le SMS de confirmation s'affiche dans le terminal de `supabase functions serve` (pas de vrai SMS en local).

L'écran « Commander pour un client » du tableau de bord (agents) et de l'app relais arrive au sprint 8 : il appellera exactement cette fonction.

## Les commandes de tous les jours

|Je veux…|Commande|
|-|-|
|Démarrer la base locale|`supabase start`|
|Arrêter la base locale|`supabase stop`|
|Tout remettre à zéro|`supabase db reset`|
|Créer une nouvelle migration|`supabase migration new nom\\\\\\\_en\\\\\\\_minuscules`|
|Tester la base|`docker exec -i supabase\\\\\\\_db\\\\\\\_yobbu-kit psql -U postgres -v ON\\\\\\\_ERROR\\\\\\\_STOP=1 < supabase/tests/scenario\\\\\\\_course.sql` (puis `scenario\\\\\\\_yobbu\\\\\\\_pour\\\\\\\_tous.sql`)|
|Lancer les fonctions serveur|`supabase functions serve`|
|Tester les fonctions serveur|`deno test --allow-env supabase/functions/\\\\\\\_shared/outils\\\\\\\_test.ts`|
|Vérifier le code Flutter|`flutter analyze` puis `flutter test` dans le dossier concerné|

## Mettre en ligne (staging, puis production)

1. Créer un projet sur https://supabase.com (un pour le test, un pour la production).
2. `supabase link --project-ref <id du projet>` puis `supabase db push` (applique les migrations).
3. `supabase functions deploy estimer\\\\\\\_course`, `supabase functions deploy creer\\\\\\\_course` et `supabase functions deploy creer\\\\\\\_course\\\\\\\_assistee`. Pour les SMS de confirmation : `supabase secrets set SMS\\\\\\\_API\\\\\\\_URL=... SMS\\\\\\\_API\\\\\\\_KEY=...`.
4. Activer **pg\_cron** (Database › Extensions), puis dans l'éditeur SQL :

```sql
   select cron.schedule('relancer-attributions', '\\\\\\\* \\\\\\\* \\\\\\\* \\\\\\\* \\\\\\\*', $$select public.relancer\\\\\\\_toutes\\\\\\\_les\\\\\\\_attributions()$$);
   ```

5. Configurer un vrai fournisseur de SMS (Authentication › Providers › Phone).
6. Ne **jamais** charger `seed.sql` en production : remplacer la zone d'exemple par le contour réel de la zone pilote.

## Nos règles de code

* Une tâche = une branche (`feat/…`, `fix/…`) = une demande de fusion relue par l'autre.
* Tout ce qui touche un statut, un prix ou de l'argent se fait **dans la base ou une fonction serveur**, jamais dans l'application.
* Toute nouvelle règle métier = un test ajouté dans `supabase/tests/`.
* Aucune clé secrète dans le code ni dans GitHub (`service\\\\\\\_role`, clés de paiement, clés de signature).
* Les textes visibles passent par `yobbu\\\\\\\_i18n` (français + wolof, relus par Sokhna Mame Fatim).
* **Yobbu pour tous** : chaque nouvel écran a une icône pour chaque action, un bouton haut-parleur et sa consigne dans `Consigne` (avec son fichier audio), les couleurs vert/rouge à leur place, et un bouton « Appeler ». Une demande de fusion qui ajoute un écran sans tout cela est refusée.
* Avant chaque version : faire essayer les nouveaux écrans à 2 ou 3 personnes qui ne lisent pas, sans les aider (ENF-23).

## Écarts avec la spécification, à noter dans le journal des décisions

* **Table `offres` ajoutée** : elle garde la trace des offres envoyées aux partenaires (15 s pour répondre). Le modèle passe de 20 à 21 tables.
* **Fonctions `prix\\\\\\\_pour`, `mes\\\\\\\_lieux`, `telephone\\\\\\\_client`, `trouver\\\\\\\_client`** : petites fonctions de lecture pour les écrans (estimation, lieux favoris, bouton « Appeler », recherche d'un client par un relais).
* **Vue `gains\\\\\\\_relais`** : la commission des relais est calculée à partir des courses terminées, sans table de plus.
* **Colonne `taux\\\\\\\_commission` dans `grilles\\\\\\\_tarifaires`** : la commission devient réglable par zone (12 % par défaut).
* **Fonction `suivi\\\\\\\_course`** : renvoie au client le statut, le chauffeur et sa position en un seul appel.
* **Gestion de l'état Flutter** : le kit commence avec des écrans simples (`setState`) pour démarrer vite. Passez à Riverpod, comme prévu dans le guide, quand les écrans grandissent.

## Quand on est bloqué

1. **Lire le message d'erreur en entier**, et le chercher tel quel sur Internet.
2. **La documentation officielle** : https://docs.flutter.dev · https://supabase.com/docs · https://docs.fleaflet.dev (cartes).
3. **Demander à l'autre** : 10 minutes à deux valent souvent 2 heures seul.
4. **Demander à Claude** : coller le fichier concerné et le message d'erreur complet, et dire ce que vous attendiez.
5. **Bloqué plus d'une demi-journée** : on le dit dans le point écrit de la semaine sur WhatsApp (ou avant), et on retire la fonction du sprint si besoin.

