-- 0003 — Logique métier des courses
-- Tout ce qui touche un statut, un prix ou de l'argent se fait ici, jamais dans l'application.

-- ---------------------------------------------------------------- Outils
create function public.est_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profils where id = auth.uid() and role = 'admin' and not suspendu)
$$;

create function public.mon_partenaire_id() returns uuid
language sql stable security definer set search_path = public as $$
  select id from public.partenaires where profil_id = auth.uid()
$$;

create function public.point(lon double precision, lat double precision) returns geography
language sql immutable as $$ select st_setsrid(st_makepoint(lon, lat), 4326)::geography $$;

create function public.zone_de(p geography) returns uuid
language sql stable as $$
  select id from public.zones where active and st_covers(perimetre, p) limit 1
$$;

create function public.journaliser(p_course uuid, p_commande uuid, p_type text, p_donnees jsonb default '{}')
returns void language sql security definer set search_path = public as $$
  insert into public.evenements (course_id, commande_id, auteur_id, type, donnees)
  values (p_course, p_commande, auth.uid(), p_type, p_donnees)
$$;

-- ---------------------------------------------------------------- Prix (RM-01 à RM-03)
-- prix = base + km × prix_km + minutes × prix_minute, au moins le minimum, arrondi aux 50 FCFA supérieurs.
create function public.estimer_prix(p_zone uuid, p_service public.service, p_distance_m integer, p_duree_s integer)
returns integer language plpgsql stable as $$
declare g public.grilles_tarifaires; brut numeric;
begin
  select * into g from public.grilles_tarifaires where zone_id = p_zone and service = p_service;
  if not found then raise exception 'zone_sans_tarif'; end if;
  brut := g.prix_base + g.prix_km * p_distance_m / 1000.0 + g.prix_minute * p_duree_s / 60.0;
  brut := greatest(brut, g.prix_minimum);
  return (ceil(brut / 50.0) * 50)::integer;
end $$;

-- Prix d'un trajet à partir du point de départ (utilisé par la fonction serveur estimer_course)
create function public.prix_pour(dep_lon double precision, dep_lat double precision, distance_m integer, duree_s integer)
returns integer language plpgsql stable as $$
declare z uuid := public.zone_de(public.point(dep_lon, dep_lat));
begin
  if z is null then raise exception 'hors_zone'; end if;
  return public.estimer_prix(z, 'transport', distance_m, duree_s);
end $$;

-- ---------------------------------------------------------------- Création d'une course (EF-TRA-02 à 05)
-- Fonction interne : utilisée par creer_course (le client lui-même) et creer_course_pour (agent, relais).
create function public.creer_course_interne(
  p_client uuid, p_depart geography, p_arrivee geography, p_distance_m integer, p_duree_s integer,
  p_depart_texte text, p_arrivee_texte text, p_mode public.mode_paiement, p_cle text,
  p_canal public.canal_commande, p_saisie_par uuid
) returns public.courses language plpgsql security definer set search_path = public as $$
declare z uuid; c public.courses;
begin
  if p_cle is not null then
    select * into c from public.courses where cle_idempotence = p_cle;
    if found then return c; end if;          -- ENF-08 : jamais de course en double
  end if;
  z := public.zone_de(p_depart);
  if z is null then raise exception 'hors_zone'; end if;
  if exists (select 1 from public.courses where client_id = p_client
             and statut in ('recherche', 'acceptee', 'arrivee', 'en_cours')) then
    raise exception 'course_deja_en_cours';
  end if;
  insert into public.courses (client_id, zone_id, depart, arrivee, depart_texte, arrivee_texte,
                              distance_m, duree_s, prix_estime, mode_paiement, cle_idempotence, canal, saisie_par)
  values (p_client, z, p_depart, p_arrivee, p_depart_texte, p_arrivee_texte, p_distance_m, p_duree_s,
          public.estimer_prix(z, 'transport', p_distance_m, p_duree_s), p_mode, p_cle, p_canal, p_saisie_par)
  returning * into c;
  perform public.journaliser(c.id, null, 'creee', jsonb_build_object('canal', p_canal, 'prix', c.prix_estime));
  perform public.attribution_interne(c.id);
  select * into c from public.courses where id = c.id;
  return c;
end $$;

create function public.creer_course(
  dep_lon double precision, dep_lat double precision, arr_lon double precision, arr_lat double precision,
  distance_m integer, duree_s integer, depart_texte text default null, arrivee_texte text default null,
  mode public.mode_paiement default 'especes', cle text default null
) returns public.courses language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'non_connecte'; end if;
  return public.creer_course_interne(auth.uid(), public.point(dep_lon, dep_lat), public.point(arr_lon, arr_lat),
    distance_m, duree_s, depart_texte, arrivee_texte, mode, cle, 'appli', null);
end $$;

-- ---------------------------------------------------------------- Attribution (EF-PAR-04, RM-05 à RM-07)
-- Le partenaire en ligne le plus proche (5 km max) qui n'a pas encore reçu cette offre.
-- Fonction interne, sans contrôle d'identité : elle est appelée par d'autres fonctions qui ont déjà vérifié.
create function public.attribution_interne(p_course uuid) returns void
language plpgsql security definer set search_path = public as $$
declare c public.courses; choisi uuid;
begin
  select * into c from public.courses where id = p_course for update;
  if c.statut <> 'recherche' then return; end if;
  if exists (select 1 from public.offres where course_id = p_course and statut = 'en_attente' and expire_le > now()) then
    return;                                    -- une offre est déjà en cours
  end if;
  select p.id into choisi
  from public.partenaires p
  where p.en_ligne and p.statut_validation = 'valide' and p.position is not null
    and p.position_le > now() - interval '2 minutes'
    and st_dwithin(p.position, c.depart, 5000)
    and not exists (select 1 from public.offres o where o.course_id = p_course and o.partenaire_id = p.id)
    and not exists (select 1 from public.courses x where x.partenaire_id = p.id
                    and x.statut in ('acceptee', 'arrivee', 'en_cours'))
  order by st_distance(p.position, c.depart)
  limit 1;

  if choisi is null then
    if (select count(*) from public.offres where course_id = p_course) >= 5
       or c.cree_le < now() - interval '3 minutes'
       or not exists (select 1 from public.partenaires where en_ligne and statut_validation = 'valide') then
      update public.courses set statut = 'aucun_partenaire' where id = p_course;
      perform public.journaliser(p_course, null, 'aucun_partenaire');
    end if;
    return;
  end if;
  insert into public.offres (course_id, partenaire_id) values (p_course, choisi);
  perform public.journaliser(p_course, null, 'offre_envoyee', jsonb_build_object('partenaire', choisi));
end $$;

-- Réponse du partenaire à une offre (15 secondes pour répondre)
create function public.repondre_offre(p_offre uuid, p_accepte boolean) returns public.courses
language plpgsql security definer set search_path = public as $$
declare o public.offres; c public.courses;
begin
  select * into o from public.offres where id = p_offre for update;
  if not found or o.partenaire_id is distinct from public.mon_partenaire_id() then raise exception 'non_autorise'; end if;
  if o.statut <> 'en_attente' then raise exception 'offre_deja_traitee'; end if;

  if p_accepte and o.expire_le > now() then
    update public.offres set statut = 'acceptee' where id = p_offre;
    update public.courses set partenaire_id = o.partenaire_id, statut = 'acceptee'
      where id = o.course_id and statut = 'recherche' returning * into c;
    if c.id is null then raise exception 'course_plus_disponible'; end if;
    perform public.journaliser(c.id, null, 'acceptee');
    return c;
  end if;

  update public.offres set statut = case when o.expire_le > now() then 'refusee'::public.statut_offre
                                         else 'expiree'::public.statut_offre end
    where id = p_offre;
  perform public.attribution_interne(o.course_id);
  select * into c from public.courses where id = o.course_id;
  return c;
end $$;

-- Relance des offres expirées : appelée chaque minute par pg_cron.
create function public.relancer_toutes_les_attributions() returns integer
language plpgsql security definer set search_path = public as $$
declare r record; n integer := 0;
begin
  update public.offres set statut = 'expiree' where statut = 'en_attente' and expire_le <= now();
  for r in select id from public.courses where statut = 'recherche' loop
    perform public.attribution_interne(r.id); n := n + 1;
  end loop;
  return n;
end $$;

-- ---------------------------------------------------------------- Avancement (RM-08 à RM-12)
create function public.avancer_course(p_course uuid, p_statut public.statut_course) returns public.courses
language plpgsql security definer set search_path = public as $$
declare c public.courses; g public.grilles_tarifaires; pf uuid; com integer;
begin
  select * into c from public.courses where id = p_course for update;
  if not found or c.partenaire_id is distinct from public.mon_partenaire_id() then raise exception 'non_autorise'; end if;
  if not ((c.statut = 'acceptee' and p_statut = 'arrivee')
       or (c.statut = 'arrivee' and p_statut = 'en_cours')
       or (c.statut = 'en_cours' and p_statut = 'terminee')) then
    raise exception 'transition_interdite: % -> %', c.statut, p_statut;
  end if;

  if p_statut = 'terminee' then
    select * into g from public.grilles_tarifaires where zone_id = c.zone_id and service = 'transport';
    com := round(c.prix_estime * g.taux_commission)::integer;
    update public.courses set statut = 'terminee', prix_final = c.prix_estime, commission = com
      where id = p_course returning * into c;
    insert into public.portefeuilles (partenaire_id) values (c.partenaire_id)
      on conflict (partenaire_id) do nothing;
    select id into pf from public.portefeuilles where partenaire_id = c.partenaire_id;
    if c.mode_paiement = 'especes' then
      -- le partenaire a reçu l'argent en main : on retient seulement la commission
      insert into public.mouvements (portefeuille_id, type, montant, course_id) values (pf, 'commission', -com, c.id);
      update public.portefeuilles set solde = solde - com where id = pf;
    else
      insert into public.mouvements (portefeuille_id, type, montant, course_id) values (pf, 'gain', c.prix_final - com, c.id);
      update public.portefeuilles set solde = solde + c.prix_final - com where id = pf;
    end if;
  else
    update public.courses set statut = p_statut where id = p_course returning * into c;
  end if;
  perform public.journaliser(c.id, null, p_statut::text);
  return c;
end $$;

create function public.annuler_course(p_course uuid, p_motif text default null) returns public.courses
language plpgsql security definer set search_path = public as $$
declare c public.courses;
begin
  select * into c from public.courses where id = p_course for update;
  if not found then raise exception 'non_autorise'; end if;
  if auth.uid() is distinct from c.client_id and c.partenaire_id is distinct from public.mon_partenaire_id()
     and auth.uid() is distinct from c.saisie_par and not public.est_admin() then
    raise exception 'non_autorise';
  end if;
  if c.statut not in ('recherche', 'acceptee', 'arrivee', 'aucun_partenaire') then raise exception 'trop_tard_pour_annuler'; end if;
  update public.courses set statut = 'annulee', motif_annulation = p_motif where id = p_course returning * into c;
  update public.offres set statut = 'expiree' where course_id = p_course and statut = 'en_attente';
  perform public.journaliser(c.id, null, 'annulee', jsonb_build_object('motif', p_motif));
  return c;
end $$;

-- ---------------------------------------------------------------- Partenaire : position et disponibilité
create function public.mettre_position(lon double precision, lat double precision, en_ligne boolean default true)
returns void language plpgsql security definer set search_path = public as $$
begin
  update public.partenaires
     set position = public.point(lon, lat), position_le = now(), en_ligne = mettre_position.en_ligne
   where profil_id = auth.uid() and statut_validation = 'valide';
  if not found then raise exception 'partenaire_non_valide'; end if;
end $$;

-- ---------------------------------------------------------------- Notes (EF-TRA-08)
create function public.noter_course(p_course uuid, p_valeur smallint, p_commentaire text default null)
returns void language plpgsql security definer set search_path = public as $$
declare c public.courses; cible uuid;
begin
  select * into c from public.courses where id = p_course;
  if c.statut <> 'terminee' then raise exception 'course_non_terminee'; end if;
  if auth.uid() = c.client_id then
    select profil_id into cible from public.partenaires where id = c.partenaire_id;
  elsif c.partenaire_id = public.mon_partenaire_id() then
    cible := c.client_id;
  else
    raise exception 'non_autorise';
  end if;
  insert into public.notes (course_id, auteur_id, cible_id, valeur, commentaire)
  values (p_course, auth.uid(), cible, p_valeur, p_commentaire);
  update public.profils set note_moyenne = (select round(avg(valeur), 1) from public.notes where cible_id = cible)
   where id = cible;
end $$;

-- ---------------------------------------------------------------- Suivi en un appel
create function public.suivi_course(p_course uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', c.id, 'statut', c.statut, 'prix', coalesce(c.prix_final, c.prix_estime), 'mode_paiement', c.mode_paiement,
    'partenaire', case when p.id is null then null else jsonb_build_object(
       'nom', pr.nom, 'telephone', pr.telephone, 'photo_url', pr.photo_url, 'plaque', p.plaque,
       'type_vehicule', p.type_vehicule, 'note', pr.note_moyenne,
       'lon', st_x(p.position::geometry), 'lat', st_y(p.position::geometry)) end)
  from public.courses c
  left join public.partenaires p on p.id = c.partenaire_id
  left join public.profils pr on pr.id = p.profil_id
  where c.id = p_course
    and (c.client_id = auth.uid() or c.saisie_par = auth.uid() or c.partenaire_id = public.mon_partenaire_id() or public.est_admin())
$$;
