-- 0005 — Yobbu pour tous : utiliser Yobbu sans savoir lire (exigences EF-ACC-01 à 12)
--   * commande assistée : un agent ou un relais commande pour un client (EF-ACC-06, 11)
--   * messages vocaux entre client et partenaire (EF-ACC-10)
--   * préférences : langue et mode « Je préfère écouter » (EF-ACC-12)

-- ---------------------------------------------------------------- Qui peut commander pour un autre ?
create function public.mon_relais() returns public.relais
language sql stable security definer set search_path = public as $$
  select * from public.relais where profil_id = auth.uid() and actif
$$;

create function public.peut_assister() returns boolean
language sql stable security definer set search_path = public as $$
  select public.est_admin() or exists (select 1 from public.relais where profil_id = auth.uid() and actif)
$$;

-- ---------------------------------------------------------------- Commande assistée (CU-14)
-- Le client existe déjà (la fonction serveur creer_course_assistee crée son compte à partir
-- de son numéro s'il n'en a pas). L'agent choisit le canal ; un relais est toujours « relais ».
create function public.creer_course_pour(
  p_client uuid, dep_lon double precision, dep_lat double precision, arr_lon double precision, arr_lat double precision,
  distance_m integer, duree_s integer, depart_texte text default null, arrivee_texte text default null,
  canal public.canal_commande default 'telephone', mode public.mode_paiement default 'especes', cle text default null
) returns public.courses language plpgsql security definer set search_path = public as $$
declare r public.relais; v_canal public.canal_commande := canal; d geography := public.point(dep_lon, dep_lat);
begin
  if not public.peut_assister() then raise exception 'non_autorise'; end if;
  if p_client = auth.uid() then raise exception 'utiliser_creer_course'; end if;
  if not exists (select 1 from public.profils where id = p_client and role = 'client' and not suspendu) then
    raise exception 'client_inconnu';
  end if;
  if not public.est_admin() then
    r := public.mon_relais();
    v_canal := 'relais';
    if public.zone_de(d) is distinct from r.zone_id then raise exception 'hors_zone_du_relais'; end if;
  elsif v_canal = 'appli' then
    raise exception 'canal_invalide';
  end if;
  return public.creer_course_interne(p_client, d, public.point(arr_lon, arr_lat), distance_m, duree_s,
    depart_texte, arrivee_texte, mode, cle, v_canal, auth.uid());
end $$;

-- Gains des relais : une commission par commande assistée terminée (suivie au tableau de bord)
create view public.gains_relais with (security_invoker = true) as
select r.id as relais_id, r.nom_point, pr.telephone,
       count(c.id) filter (where c.statut = 'terminee') as courses_terminees,
       count(c.id) filter (where c.statut = 'terminee') * r.commission as commission_due
from public.relais r
join public.profils pr on pr.id = r.profil_id
left join public.courses c on c.saisie_par = r.profil_id and c.canal = 'relais'
group by r.id, r.nom_point, pr.telephone, r.commission;

-- ---------------------------------------------------------------- Messages vocaux (EF-ACC-10)
create function public.participe(p_course uuid, p_commande uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(
    (select c.client_id = auth.uid() or c.partenaire_id = public.mon_partenaire_id()
       from public.courses c where c.id = p_course),
    (select c.client_id = auth.uid() or c.partenaire_id = public.mon_partenaire_id()
       from public.commandes c where c.id = p_commande),
    false)
$$;

create function public.envoyer_vocal(p_course uuid, p_commande uuid, p_audio_chemin text, p_duree_s integer)
returns public.messages_vocaux language plpgsql security definer set search_path = public as $$
declare m public.messages_vocaux; actif boolean;
begin
  if not public.participe(p_course, p_commande) then raise exception 'non_autorise'; end if;
  select coalesce(
    (select statut in ('acceptee', 'arrivee', 'en_cours') from public.courses where id = p_course),
    (select statut in ('acceptee', 'en_preparation', 'prete', 'recuperee') from public.commandes where id = p_commande),
    false) into actif;
  if not actif then raise exception 'conversation_fermee'; end if;
  insert into public.messages_vocaux (course_id, commande_id, expediteur_id, audio_chemin, duree_s)
  values (p_course, p_commande, auth.uid(), p_audio_chemin, p_duree_s) returning * into m;
  return m;
end $$;

create function public.marquer_vocal_ecoute(p_vocal uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  update public.messages_vocaux v set ecoute_le = now()
   where v.id = p_vocal and v.ecoute_le is null and v.expediteur_id <> auth.uid()
     and public.participe(v.course_id, v.commande_id);
end $$;

create policy vocaux_lire on public.messages_vocaux for select
  using (public.participe(course_id, commande_id) or public.est_admin());

-- ---------------------------------------------------------------- Préférences (EF-ACC-12)
create function public.mettre_preferences(p_langue public.langue, p_guidage_vocal boolean)
returns public.profils language sql security definer set search_path = public as $$
  update public.profils set langue = p_langue, guidage_vocal = p_guidage_vocal
   where id = auth.uid() returning *
$$;

-- Bouton « Appeler » du partenaire (EF-ACC-05) : le numéro du client, seulement pendant la course
create function public.telephone_client(p_course uuid) returns text
language sql stable security definer set search_path = public as $$
  select p.telephone from public.courses c join public.profils p on p.id = c.client_id
  where c.id = p_course and c.partenaire_id = public.mon_partenaire_id()
    and c.statut in ('acceptee', 'arrivee', 'en_cours')
$$;

-- Lieux favoris avec leur icône, prêts pour l'écran de commande (EF-ACC-03)
create function public.mes_lieux() returns table (id uuid, libelle text, icone public.icone_lieu, lon double precision, lat double precision)
language sql stable security definer set search_path = public as $$
  select a.id, a.libelle, a.icone, st_x(a.position::geometry), st_y(a.position::geometry)
  from public.adresses a where a.profil_id = auth.uid() order by a.cree_le
$$;

-- ---------------------------------------------------------------- Relais : accès
create policy relais_lire on public.relais for select using (profil_id = auth.uid() or public.est_admin());
create policy relais_admin on public.relais for all using (public.est_admin()) with check (public.est_admin());

-- Un relais ou un agent doit retrouver le profil du client qu'il aide (nom + téléphone seulement).
create function public.trouver_client(p_telephone text) returns table (id uuid, nom text, telephone text)
language sql stable security definer set search_path = public as $$
  select p.id, p.nom, p.telephone from public.profils p
  where public.peut_assister() and p.telephone = p_telephone and p.role = 'client' and not p.suspendu
$$;

grant execute on all functions in schema public to authenticated;
grant select on public.gains_relais to authenticated;

-- ---------------------------------------------------------------- Stockage des fichiers audio
-- Bucket privé « vocaux » : chemin = <course_id ou commande_id>/<uuid>.m4a
-- (créé seulement quand le schéma storage de Supabase existe ; ignoré dans les tests PostgreSQL seuls)
do $$
begin
  if to_regclass('storage.buckets') is not null then
    insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
    values ('vocaux', 'vocaux', false, 1048576, array['audio/mp4', 'audio/aac', 'audio/mpeg', 'audio/ogg'])
    on conflict (id) do nothing;

    execute $p$
      create policy vocaux_deposer on storage.objects for insert to authenticated
      with check (bucket_id = 'vocaux'
        and (public.participe(nullif((storage.foldername(name))[1], '')::uuid, null)
          or public.participe(null, nullif((storage.foldername(name))[1], '')::uuid)))
    $p$;
    execute $p$
      create policy vocaux_ecouter on storage.objects for select to authenticated
      using (bucket_id = 'vocaux'
        and (public.participe(nullif((storage.foldername(name))[1], '')::uuid, null)
          or public.participe(null, nullif((storage.foldername(name))[1], '')::uuid)
          or public.est_admin()))
    $p$;
  end if;
end $$;
