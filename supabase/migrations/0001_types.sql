-- 0001 — Extensions et types énumérés
-- Spécification des exigences, section 9 (dictionnaire de données).

create extension if not exists postgis;
create extension if not exists pgcrypto;

create type public.role as enum ('client', 'partenaire', 'admin');
create type public.langue as enum ('fr', 'wo');
create type public.type_vehicule as enum ('moto', 'scooter', 'velo', 'voiture');
create type public.statut_validation as enum ('en_attente', 'valide', 'refuse', 'suspendu');
create type public.type_document as enum ('permis', 'carte_grise', 'piece_identite', 'assurance', 'photo');
create type public.service as enum ('transport', 'livraison');
create type public.mode_paiement as enum ('especes', 'wave', 'orange_money');

-- Statuts d'une course (règles RM-xx de la spécification)
create type public.statut_course as enum (
  'recherche',        -- on cherche un partenaire
  'aucun_partenaire', -- personne n'a accepté
  'acceptee',         -- un partenaire arrive
  'arrivee',          -- le partenaire est au point de départ
  'en_cours',         -- client à bord
  'terminee',
  'annulee'
);

create type public.statut_commande as enum (
  'passee', 'envoyee', 'acceptee', 'refusee', 'en_preparation',
  'prete', 'recuperee', 'livree', 'annulee'
);

create type public.statut_offre as enum ('en_attente', 'acceptee', 'refusee', 'expiree');
create type public.statut_paiement as enum ('en_attente', 'reussi', 'echoue', 'rembourse');
create type public.type_mouvement as enum ('gain', 'commission', 'retrait', 'ajustement');
create type public.statut_reclamation as enum ('ouverte', 'en_cours', 'resolue');

-- Yobbu pour tous (exigences EF-ACC)
create type public.canal_commande as enum ('appli', 'telephone', 'whatsapp', 'relais');
create type public.icone_lieu as enum ('maison', 'travail', 'marche', 'mosquee', 'ecole', 'sante', 'autre');
