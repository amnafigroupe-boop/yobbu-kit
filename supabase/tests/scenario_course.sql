-- Scénario complet d'une course : prix, attribution, refus, acceptation, statuts, commission, notes, accès.
-- Lancer : psql "<url de la base>" -v ON_ERROR_STOP=1 -f supabase/tests/scenario_course.sql
-- Tout se passe dans une transaction annulée à la fin : la base reste propre.
\set QUIET on
\o /dev/null
begin;

-- Outils partagés par les scénarios de test (créés dans la transaction, effacés au rollback).
create schema tests;
grant usage on schema tests to authenticated;

create function tests.ok(condition boolean, message text) returns void language plpgsql as $$
begin
  if condition is not true then raise exception 'ÉCHEC : %', message; end if;
  raise notice 'OK : %', message;
end $$;

-- Vérifie qu'une instruction échoue avec un message contenant « attendu »
create function tests.echoue(instruction text, attendu text, message text) returns void language plpgsql as $$
begin
  execute instruction;
  raise exception 'ÉCHEC : % (aucune erreur levée)', message;
exception when others then
  if sqlerrm like 'ÉCHEC%' then raise; end if;
  if position(attendu in sqlerrm) = 0 then
    raise exception 'ÉCHEC : % (erreur inattendue : %)', message, sqlerrm;
  end if;
  raise notice 'OK : %', message;
end $$;

create function tests.id(nom text) returns uuid language sql stable as $$
  select current_setting('tests.' || nom)::uuid
$$;

-- Crée un compte (le profil est créé par le déclencheur) et retient son id
create function tests.compte(nom text, telephone text) returns uuid language plpgsql as $$
declare i uuid := gen_random_uuid();
begin
  insert into auth.users (id, phone) values (i, telephone);
  perform set_config('tests.' || nom, i::text, false);
  return i;
end $$;

grant execute on all functions in schema tests to authenticated;


-- ------------------------------------------------------------ Préparation (en administrateur de la base)
select tests.compte('client', '+221771111111');
select tests.compte('client2', '+221773333333');
select tests.compte('p1', '+221772222222');
select tests.compte('p2', '+221774444444');
update public.profils set role = 'partenaire' where id in (tests.id('p1'), tests.id('p2'));
insert into public.partenaires (profil_id, plaque, statut_validation) values
  (tests.id('p1'), 'DK-1111-A', 'valide'), (tests.id('p2'), 'DK-2222-B', 'valide');

set role authenticated;

-- Les deux partenaires passent en ligne (p1 est le plus proche du départ)
select set_config('request.jwt.claim.sub', tests.id('p1')::text, false);
select public.mettre_position(-17.4440, 14.6830, true);
select set_config('request.jwt.claim.sub', tests.id('p2')::text, false);
select public.mettre_position(-17.4300, 14.6950, true);

-- ------------------------------------------------------------ Le client commande
select set_config('request.jwt.claim.sub', tests.id('client')::text, false);
select set_config('tests.course', (public.creer_course(-17.4450, 14.6800, -17.4300, 14.6950, 3000, 600,
  'Marché Sandaga', 'Place de l''Indépendance', 'especes', 'cle-001')).id::text, false);

select tests.ok((select prix_estime from public.courses where id = tests.id('course')) = 750,
  'prix = 300 + 3 km × 150 = 750 FCFA, arrondi aux 50 FCFA');
select tests.ok(public.prix_pour(-17.4450, 14.6800, 3000, 600) = 750, 'l''estimation donne le même prix que la course');
select tests.ok((select statut from public.courses where id = tests.id('course')) = 'recherche', 'la course est en recherche');
select tests.ok((select canal from public.courses where id = tests.id('course')) = 'appli', 'canal = appli pour une commande faite soi-même');
select tests.ok((public.creer_course(-17.4450, 14.6800, -17.4300, 14.6950, 3000, 600, null, null, 'especes', 'cle-001')).id
  = tests.id('course'), 'même clé d''idempotence = même course (pas de doublon)');
select tests.echoue($$select public.creer_course(-17.4450, 14.6800, -17.43, 14.69, 3000, 600, null, null, 'especes', 'cle-002')$$,
  'course_deja_en_cours', 'une deuxième course en même temps est refusée');
select tests.echoue($$select public.creer_course(-17.2000, 14.8000, -17.19, 14.81, 1000, 200)$$,
  'hors_zone', 'une course hors zone est refusée');

-- Le client ne peut ni changer le prix ni son rôle
update public.courses set prix_estime = 100 where id = tests.id('course');
select tests.ok((select prix_estime from public.courses where id = tests.id('course')) = 750, 'le client ne peut pas changer le prix');
select tests.echoue($$update public.profils set role = 'admin' where id = auth.uid()$$, 'row-level security',
  'le client ne peut pas se donner le rôle admin');

-- Un autre client ne voit pas la course
select set_config('request.jwt.claim.sub', tests.id('client2')::text, false);
select tests.ok((select count(*) from public.courses) = 0, 'un autre client ne voit pas la course');
select tests.ok(public.suivi_course(tests.id('course')) is null, 'un autre client ne peut pas suivre la course');

-- ------------------------------------------------------------ Attribution
select set_config('request.jwt.claim.sub', tests.id('p1')::text, false);
select set_config('tests.offre1', (select id from public.offres where statut = 'en_attente')::text, false);
select tests.ok(current_setting('tests.offre1') <> '', 'l''offre part d''abord au partenaire le plus proche (p1)');

select set_config('request.jwt.claim.sub', tests.id('p2')::text, false);
select tests.echoue($$select public.repondre_offre(tests.id('offre1'), true)$$, 'non_autorise',
  'p2 ne peut pas accepter l''offre de p1');

select set_config('request.jwt.claim.sub', tests.id('p1')::text, false);
select public.repondre_offre(tests.id('offre1'), false);
select tests.ok((select statut from public.offres where id = tests.id('offre1')) = 'refusee', 'p1 refuse l''offre');

select set_config('request.jwt.claim.sub', tests.id('p2')::text, false);
select set_config('tests.offre2', (select id from public.offres where statut = 'en_attente')::text, false);
select tests.ok(current_setting('tests.offre2') <> '', 'après le refus, l''offre passe à p2');
select public.repondre_offre(tests.id('offre2'), true);
select tests.ok((select statut from public.courses where id = tests.id('course')) = 'acceptee', 'p2 accepte : course acceptée');

-- ------------------------------------------------------------ Avancement et argent
select tests.echoue($$select public.avancer_course(tests.id('course'), 'terminee')$$, 'transition_interdite',
  'on ne peut pas sauter d''étape');
select public.avancer_course(tests.id('course'), 'arrivee');
select public.avancer_course(tests.id('course'), 'en_cours');
select public.avancer_course(tests.id('course'), 'terminee');
select tests.ok((select prix_final from public.courses where id = tests.id('course')) = 750, 'prix final = 750 FCFA');
select tests.ok((select commission from public.courses where id = tests.id('course')) = 90, 'commission 12 % = 90 FCFA');
select tests.ok((select solde from public.portefeuilles) = -90,
  'paiement en espèces : le portefeuille de p2 doit 90 FCFA de commission');

select set_config('request.jwt.claim.sub', tests.id('client')::text, false);
select public.noter_course(tests.id('course'), 5::smallint, 'Très bien');
reset role;
select tests.ok((select note_moyenne from public.profils where id = tests.id('p2')) = 5.0, 'la note du chauffeur est mise à jour');
set role authenticated;
select set_config('request.jwt.claim.sub', tests.id('client')::text, false);
select tests.echoue($$select public.annuler_course(tests.id('course'))$$, 'trop_tard_pour_annuler',
  'une course terminée ne peut plus être annulée');

-- ------------------------------------------------------------ Offre expirée puis relance automatique
select set_config('tests.course2', (public.creer_course(-17.4450, 14.6800, -17.4400, 14.6850, 1000, 200)).id::text, false);
reset role;
select tests.ok((select partenaire_id from public.offres where course_id = tests.id('course2') and statut = 'en_attente')
  = (select id from public.partenaires where profil_id = tests.id('p1')), 'nouvelle course : offre à p1');
update public.offres set expire_le = now() - interval '1 second' where course_id = tests.id('course2');
select public.relancer_toutes_les_attributions();
select tests.ok((select count(*) from public.offres where course_id = tests.id('course2') and statut = 'expiree') = 1,
  'l''offre non répondue expire après 15 secondes');
select tests.ok((select partenaire_id from public.offres where course_id = tests.id('course2') and statut = 'en_attente')
  = (select id from public.partenaires where profil_id = tests.id('p2')), 'la relance envoie l''offre à p2');

set role authenticated;
select set_config('request.jwt.claim.sub', tests.id('client')::text, false);
select public.annuler_course(tests.id('course2'), 'J''ai trouvé un taxi');
select tests.ok((select statut from public.courses where id = tests.id('course2')) = 'annulee', 'le client annule avant l''arrivée');

-- ------------------------------------------------------------ Personne en ligne
select set_config('request.jwt.claim.sub', tests.id('p1')::text, false);
select public.mettre_position(-17.4440, 14.6830, false);
select set_config('request.jwt.claim.sub', tests.id('p2')::text, false);
select public.mettre_position(-17.4300, 14.6950, false);
select set_config('request.jwt.claim.sub', tests.id('client')::text, false);
select tests.ok((public.creer_course(-17.4450, 14.6800, -17.4400, 14.6850, 1000, 200)).statut = 'aucun_partenaire',
  'aucun partenaire en ligne : le client est prévenu tout de suite');

reset role;
\echo '>>> Tous les tests sont passés.'
rollback;
