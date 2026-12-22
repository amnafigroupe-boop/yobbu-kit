-- 0002 — Tables
-- 21 tables : les 20 de la spécification + `offres` (trace des offres envoyées aux partenaires).
-- Convention : id uuid, cree_le / modifie_le en timestamptz, montants en FCFA (integer).

-- ---------------------------------------------------------------- Comptes
create table public.profils (
  id            uuid primary key references auth.users (id) on delete cascade,
  telephone     text unique not null,
  nom           text not null default 'Nouveau client',
  photo_url     text,
  langue        public.langue not null default 'fr',
  guidage_vocal boolean not null default false,   -- EF-ACC-12 : « Je préfère écouter »
  role          public.role not null default 'client',
  note_moyenne  numeric(2,1) check (note_moyenne between 0 and 5),
  suspendu      boolean not null default false,
  cree_le       timestamptz not null default now(),
  modifie_le    timestamptz not null default now()
);

create table public.zones (
  id        uuid primary key default gen_random_uuid(),
  nom       text not null,
  perimetre geography(Polygon, 4326) not null,
  active    boolean not null default true,
  cree_le   timestamptz not null default now()
);

create table public.partenaires (
  id                uuid primary key default gen_random_uuid(),
  profil_id         uuid unique not null references public.profils (id) on delete cascade,
  type_vehicule     public.type_vehicule not null default 'moto',
  plaque            text not null,
  statut_validation public.statut_validation not null default 'en_attente',
  en_ligne          boolean not null default false,
  position          geography(Point, 4326),
  position_le       timestamptz,
  fait_livraisons   boolean not null default true,
  cree_le           timestamptz not null default now(),
  modifie_le        timestamptz not null default now()
);
create index partenaires_position_idx on public.partenaires using gist (position);

create table public.documents_partenaire (
  id            uuid primary key default gen_random_uuid(),
  partenaire_id uuid not null references public.partenaires (id) on delete cascade,
  type          public.type_document not null,
  fichier       text not null,
  statut        public.statut_validation not null default 'en_attente',
  cree_le       timestamptz not null default now()
);

create table public.adresses (
  id          uuid primary key default gen_random_uuid(),
  profil_id   uuid not null references public.profils (id) on delete cascade,
  libelle     text not null default 'Mon repère',
  icone       public.icone_lieu not null default 'autre',   -- EF-ACC-03 : repère reconnaissable sans lire
  position    geography(Point, 4326) not null,
  repere      text,                                      -- « derrière la mosquée »
  note_vocale text,                                      -- chemin d'un court vocal qui décrit le lieu
  cree_le     timestamptz not null default now()
);

create table public.appareils (
  id         uuid primary key default gen_random_uuid(),
  profil_id  uuid not null references public.profils (id) on delete cascade,
  jeton_push text not null unique,
  plateforme text not null check (plateforme in ('android', 'ios')),
  cree_le    timestamptz not null default now()
);

create table public.grilles_tarifaires (
  id              uuid primary key default gen_random_uuid(),
  zone_id         uuid not null references public.zones (id) on delete cascade,
  service         public.service not null,
  prix_base       integer not null check (prix_base >= 0),
  prix_km         integer not null check (prix_km >= 0),
  prix_minute     integer not null default 0 check (prix_minute >= 0),
  prix_minimum    integer not null check (prix_minimum >= 0),
  taux_commission numeric(4,3) not null default 0.12 check (taux_commission between 0 and 0.5),
  unique (zone_id, service)
);

-- ---------------------------------------------------------------- Relais de quartier (EF-ACC-11)
create table public.relais (
  id         uuid primary key default gen_random_uuid(),
  profil_id  uuid unique not null references public.profils (id) on delete cascade,
  zone_id    uuid not null references public.zones (id),
  nom_point  text not null,
  commission integer not null default 100 check (commission >= 0),  -- FCFA par commande assistée livrée, à confirmer
  actif      boolean not null default true,
  cree_le    timestamptz not null default now()
);

-- ---------------------------------------------------------------- Transport
create table public.courses (
  id              uuid primary key default gen_random_uuid(),
  client_id       uuid not null references public.profils (id),
  partenaire_id   uuid references public.partenaires (id),
  zone_id         uuid not null references public.zones (id),
  depart          geography(Point, 4326) not null,
  arrivee         geography(Point, 4326) not null,
  depart_texte    text,
  arrivee_texte   text,
  distance_m      integer not null check (distance_m >= 0),
  duree_s         integer not null check (duree_s >= 0),
  prix_estime     integer not null check (prix_estime >= 0),
  prix_final      integer check (prix_final >= 0),
  commission      integer check (commission >= 0),
  mode_paiement   public.mode_paiement not null default 'especes',
  statut          public.statut_course not null default 'recherche',
  canal           public.canal_commande not null default 'appli',     -- EF-ACC-06
  saisie_par      uuid references public.profils (id),                -- agent ou relais
  cle_idempotence text unique,
  motif_annulation text,
  cree_le         timestamptz not null default now(),
  modifie_le      timestamptz not null default now()
);
create index courses_client_idx on public.courses (client_id, cree_le desc);
create index courses_partenaire_idx on public.courses (partenaire_id, cree_le desc);
create index courses_statut_idx on public.courses (statut) where statut in ('recherche', 'acceptee', 'arrivee', 'en_cours');

create table public.offres (
  id            uuid primary key default gen_random_uuid(),
  course_id     uuid not null references public.courses (id) on delete cascade,
  partenaire_id uuid not null references public.partenaires (id) on delete cascade,
  statut        public.statut_offre not null default 'en_attente',
  expire_le     timestamptz not null default now() + interval '15 seconds',
  cree_le       timestamptz not null default now(),
  unique (course_id, partenaire_id)
);

-- ---------------------------------------------------------------- Repas
create table public.restaurants (
  id         uuid primary key default gen_random_uuid(),
  zone_id    uuid not null references public.zones (id),
  nom        text not null,
  telephone  text not null,
  whatsapp   text,
  position   geography(Point, 4326) not null,
  photo_url  text,
  ouvert     boolean not null default false,
  taux_commission numeric(4,3) not null default 0.15,
  cree_le    timestamptz not null default now()
);

create table public.plats (
  id            uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null references public.restaurants (id) on delete cascade,
  nom           text not null,
  photo_url     text,              -- EF-ACC-02 : chaque plat a sa photo réelle
  prix          integer not null check (prix > 0),
  disponible    boolean not null default true,
  cree_le       timestamptz not null default now()
);

create table public.commandes (
  id                    uuid primary key default gen_random_uuid(),
  client_id             uuid not null references public.profils (id),
  restaurant_id         uuid not null references public.restaurants (id),
  partenaire_id         uuid references public.partenaires (id),
  adresse_livraison     geography(Point, 4326) not null,
  adresse_texte         text,
  sous_total            integer not null default 0,
  frais_livraison       integer not null default 0,
  total                 integer not null default 0,
  commission            integer not null default 0,
  mode_paiement         public.mode_paiement not null default 'especes',
  statut                public.statut_commande not null default 'passee',
  canal                 public.canal_commande not null default 'appli',
  saisie_par            uuid references public.profils (id),
  temps_preparation_min integer,
  jeton_restaurant      text unique default encode(gen_random_bytes(16), 'hex'),
  cree_le               timestamptz not null default now(),
  modifie_le            timestamptz not null default now()
);

create table public.lignes_commande (
  id            uuid primary key default gen_random_uuid(),
  commande_id   uuid not null references public.commandes (id) on delete cascade,
  plat_id       uuid not null references public.plats (id),
  quantite      integer not null check (quantite >= 1),
  prix_unitaire integer not null check (prix_unitaire > 0),
  remarque      text
);

-- ---------------------------------------------------------------- Argent
create table public.paiements (
  id              uuid primary key default gen_random_uuid(),
  course_id       uuid references public.courses (id),
  commande_id     uuid references public.commandes (id),
  moyen           public.mode_paiement not null,
  montant         integer not null check (montant > 0),
  statut          public.statut_paiement not null default 'en_attente',
  reference_externe text unique,
  cree_le         timestamptz not null default now(),
  check ((course_id is null) <> (commande_id is null))
);

create table public.portefeuilles (
  id            uuid primary key default gen_random_uuid(),
  partenaire_id uuid unique not null references public.partenaires (id) on delete cascade,
  solde         integer not null default 0
);

create table public.mouvements (
  id              uuid primary key default gen_random_uuid(),
  portefeuille_id uuid not null references public.portefeuilles (id) on delete cascade,
  type            public.type_mouvement not null,
  montant         integer not null,               -- positif = crédit, négatif = débit
  course_id       uuid references public.courses (id),
  commande_id     uuid references public.commandes (id),
  cree_le         timestamptz not null default now()
);

-- ---------------------------------------------------------------- Suivi
create table public.notes (
  id          uuid primary key default gen_random_uuid(),
  course_id   uuid references public.courses (id),
  commande_id uuid references public.commandes (id),
  auteur_id   uuid not null references public.profils (id),
  cible_id    uuid not null references public.profils (id),
  valeur      smallint not null check (valeur between 1 and 5),
  commentaire text,
  cree_le     timestamptz not null default now(),
  check ((course_id is null) <> (commande_id is null)),
  unique (course_id, auteur_id),
  unique (commande_id, auteur_id)
);

create table public.reclamations (
  id          uuid primary key default gen_random_uuid(),
  course_id   uuid references public.courses (id),
  commande_id uuid references public.commandes (id),
  auteur_id   uuid not null references public.profils (id),
  categorie   text not null,
  description text,
  statut      public.statut_reclamation not null default 'ouverte',
  cree_le     timestamptz not null default now(),
  check ((course_id is null) <> (commande_id is null))
);

-- Messages vocaux entre client et partenaire (EF-ACC-10)
create table public.messages_vocaux (
  id            uuid primary key default gen_random_uuid(),
  course_id     uuid references public.courses (id) on delete cascade,
  commande_id   uuid references public.commandes (id) on delete cascade,
  expediteur_id uuid not null references public.profils (id),
  audio_chemin  text not null,
  duree_s       integer not null check (duree_s between 1 and 60),
  ecoute_le     timestamptz,
  cree_le       timestamptz not null default now(),
  check ((course_id is null) <> (commande_id is null))
);

create table public.evenements (
  id          bigint generated always as identity primary key,
  course_id   uuid references public.courses (id) on delete cascade,
  commande_id uuid references public.commandes (id) on delete cascade,
  auteur_id   uuid,
  type        text not null,
  donnees     jsonb not null default '{}',
  cree_le     timestamptz not null default now(),
  check ((course_id is null) <> (commande_id is null))
);

-- ---------------------------------------------------------------- Mises à jour automatiques
create function public.toucher_modifie_le() returns trigger language plpgsql as $$
begin new.modifie_le := now(); return new; end $$;

create trigger profils_modifie before update on public.profils for each row execute function public.toucher_modifie_le();
create trigger partenaires_modifie before update on public.partenaires for each row execute function public.toucher_modifie_le();
create trigger courses_modifie before update on public.courses for each row execute function public.toucher_modifie_le();
create trigger commandes_modifie before update on public.commandes for each row execute function public.toucher_modifie_le();

-- Un profil est créé dès qu'un compte de connexion apparaît (connexion par SMS, EF-ACC-04).
create function public.creer_profil() returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profils (id, telephone)
  values (new.id, coalesce(new.phone, new.id::text))
  on conflict (id) do nothing;
  return new;
end $$;

create trigger auth_users_creer_profil after insert on auth.users
  for each row execute function public.creer_profil();
