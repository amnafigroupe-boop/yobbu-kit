-- Scénario « Yobbu pour tous » : commande assistée par un relais ou un agent, messages vocaux,
-- préférences vocales et repères avec icône (exigences EF-ACC).
-- Lancer : psql "<url de la base>" -v ON_ERROR_STOP=1 -f supabase/tests/scenario_yobbu_pour_tous.sql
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


-- ------------------------------------------------------------ Préparation
select tests.compte('fatou', '+221776666666');     -- cliente qui ne lit pas
select tests.compte('awa', '+221778888888');       -- cliente qui appelle le service client
select tests.compte('relais', '+221777777777');    -- boutiquier relais à Médina
select tests.compte('agent', '+221775555555');     -- agent Yobbu
select tests.compte('intrus', '+221779999999');    -- simple client
select tests.compte('p1', '+221772222222');
update public.profils set role = 'admin' where id = tests.id('agent');
update public.profils set role = 'partenaire' where id = tests.id('p1');
insert into public.partenaires (profil_id, plaque, statut_validation) values (tests.id('p1'), 'DK-1111-A', 'valide');
insert into public.relais (profil_id, zone_id, nom_point, commission)
values (tests.id('relais'), '00000000-0000-0000-0000-00000000a001', 'Boutique Chez Modou', 100);

set role authenticated;
select set_config('request.jwt.claim.sub', tests.id('p1')::text, false);
select public.mettre_position(-17.4440, 14.6830, true);

-- ------------------------------------------------------------ Qui peut commander pour un autre ?
select set_config('request.jwt.claim.sub', tests.id('intrus')::text, false);
select tests.echoue(format($$select public.creer_course_pour(%L, -17.445, 14.680, -17.430, 14.695, 3000, 600)$$, tests.id('fatou')),
  'non_autorise', 'un simple client ne peut pas commander pour quelqu''un d''autre');
select tests.ok((select count(*) from public.trouver_client('+221776666666')) = 0,
  'un simple client ne peut pas chercher un autre client par son numéro');

-- ------------------------------------------------------------ Le relais commande pour Fatou
select set_config('request.jwt.claim.sub', tests.id('relais')::text, false);
select tests.ok((select count(*) from public.trouver_client('+221776666666')) = 1, 'le relais retrouve Fatou par son numéro');
select set_config('tests.course', (public.creer_course_pour(tests.id('fatou'), -17.4450, 14.6800, -17.4300, 14.6950,
  3000, 600, 'Marché Tilène', 'Hôpital Principal', 'telephone')).id::text, false);
select tests.ok((select canal from public.courses where id = tests.id('course')) = 'relais',
  'une course saisie par un relais a toujours le canal « relais »');
select tests.ok((select saisie_par from public.courses where id = tests.id('course')) = tests.id('relais'),
  'la course garde qui l''a saisie');
select tests.ok((select client_id from public.courses where id = tests.id('course')) = tests.id('fatou'),
  'la course appartient bien à Fatou');
select tests.ok(public.suivi_course(tests.id('course')) is not null, 'le relais peut suivre la course qu''il a saisie');
select tests.echoue(format($$select public.creer_course_pour(%L, -17.2000, 14.8000, -17.19, 14.81, 1000, 200)$$, tests.id('awa')),
  'hors_zone_du_relais', 'un relais ne commande que dans sa zone');

select set_config('request.jwt.claim.sub', tests.id('fatou')::text, false);
select tests.ok((select count(*) from public.courses) = 1, 'Fatou voit la course commandée pour elle');

-- ------------------------------------------------------------ L'agent Yobbu commande pour Awa (vocal WhatsApp)
select set_config('request.jwt.claim.sub', tests.id('agent')::text, false);
select tests.echoue(format($$select public.creer_course_pour(%L, -17.445, 14.680, -17.430, 14.695, 3000, 600, null, null, 'appli')$$, tests.id('awa')),
  'canal_invalide', 'l''agent doit indiquer téléphone ou WhatsApp');
select tests.ok((public.creer_course_pour(tests.id('awa'), -17.4420, 14.6900, -17.4300, 14.6950, 1500, 300,
  null, null, 'whatsapp')).canal = 'whatsapp', 'l''agent saisit une course reçue par vocal WhatsApp');

-- ------------------------------------------------------------ Messages vocaux pendant la course
select set_config('request.jwt.claim.sub', tests.id('p1')::text, false);
select public.repondre_offre((select id from public.offres where course_id = tests.id('course') and statut = 'en_attente'), true);

select set_config('request.jwt.claim.sub', tests.id('fatou')::text, false);
select set_config('tests.vocal', (public.envoyer_vocal(tests.id('course'), null,
  tests.id('course')::text || '/v1.m4a', 12)).id::text, false);
select tests.ok(current_setting('tests.vocal') <> '', 'Fatou envoie un vocal au chauffeur');
select tests.echoue(format($$select public.envoyer_vocal(%L, null, 'x/v2.m4a', 61)$$, tests.id('course')),
  'duree_s', 'un vocal dure 60 secondes au maximum');

select set_config('request.jwt.claim.sub', tests.id('intrus')::text, false);
select tests.echoue(format($$select public.envoyer_vocal(%L, null, 'x/v3.m4a', 5)$$, tests.id('course')),
  'non_autorise', 'un inconnu ne peut pas envoyer de vocal dans la course');
select tests.ok((select count(*) from public.messages_vocaux) = 0, 'un inconnu ne voit pas les vocaux');

select set_config('request.jwt.claim.sub', tests.id('p1')::text, false);
select tests.ok((select count(*) from public.messages_vocaux) = 1, 'le chauffeur reçoit le vocal');
select tests.ok(public.telephone_client(tests.id('course')) = '+221776666666', 'pendant la course, le chauffeur peut appeler Fatou');
select public.marquer_vocal_ecoute(tests.id('vocal'));
select tests.ok((select ecoute_le from public.messages_vocaux where id = tests.id('vocal')) is not null,
  'le vocal est marqué comme écouté');

-- ------------------------------------------------------------ Fin de course : commission du relais
select public.avancer_course(tests.id('course'), 'arrivee');
select public.avancer_course(tests.id('course'), 'en_cours');
select public.avancer_course(tests.id('course'), 'terminee');
select tests.echoue(format($$select public.envoyer_vocal(%L, null, 'x/v4.m4a', 5)$$, tests.id('course')),
  'conversation_fermee', 'après la course, on ne peut plus envoyer de vocal');
select tests.ok(public.telephone_client(tests.id('course')) is null, 'après la course, le numéro du client n''est plus donné');

select set_config('request.jwt.claim.sub', tests.id('agent')::text, false);
select tests.ok((select commission_due from public.gains_relais where nom_point = 'Boutique Chez Modou') = 100,
  'le relais gagne 100 FCFA pour la course livrée');
select set_config('request.jwt.claim.sub', tests.id('intrus')::text, false);
select tests.ok((select count(*) from public.gains_relais) = 0, 'un simple client ne voit pas les gains des relais');

-- ------------------------------------------------------------ Préférences et repères
select set_config('request.jwt.claim.sub', tests.id('fatou')::text, false);
select public.mettre_preferences('wo', true);
select tests.ok((select guidage_vocal and langue = 'wo' from public.profils where id = auth.uid()),
  'Fatou choisit « Je préfère écouter » en wolof');
insert into public.adresses (profil_id, libelle, icone, position)
values (auth.uid(), 'Mon étal', 'marche', public.point(-17.4450, 14.6800));
select tests.ok((select icone from public.adresses) = 'marche', 'un repère garde son icône (marché)');
select tests.ok((select icone from public.mes_lieux()) = 'marche', 'mes_lieux renvoie le repère avec son icône et sa position');
select tests.echoue(format($$insert into public.adresses (profil_id, position) values (%L, public.point(-17.44, 14.68))$$, tests.id('awa')),
  'row-level security', 'on ne peut pas créer un repère pour quelqu''un d''autre');

reset role;
\echo '>>> Tous les tests « Yobbu pour tous » sont passés.'
rollback;
