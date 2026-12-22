-- 0004 — Règles d'accès (RLS) sur toutes les tables (ENF-14)
-- Principe : chacun lit ce qui le concerne ; les changements de statut, de prix ou d'argent
-- passent uniquement par les fonctions de 0003 et 0005 (security definer).

do $$
declare t text;
begin
  foreach t in array array['profils','zones','partenaires','documents_partenaire','adresses','appareils',
    'grilles_tarifaires','relais','courses','offres','restaurants','plats','commandes','lignes_commande',
    'paiements','portefeuilles','mouvements','notes','reclamations','messages_vocaux','evenements'] loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

-- Profils : je vois et modifie le mien (sauf rôle et suspension) ; l'admin voit tout.
create policy profils_lire on public.profils for select using (id = auth.uid() or public.est_admin());
create policy profils_modifier on public.profils for update using (id = auth.uid())
  with check (id = auth.uid()
              and role = (select role from public.profils where id = auth.uid())
              and suspendu = (select suspendu from public.profils where id = auth.uid()));

-- Référentiels lisibles par tous les connectés
create policy zones_lire on public.zones for select to authenticated using (true);
create policy grilles_lire on public.grilles_tarifaires for select to authenticated using (true);
create policy restaurants_lire on public.restaurants for select to authenticated using (true);
create policy plats_lire on public.plats for select to authenticated using (true);

-- Partenaires
create policy partenaires_lire on public.partenaires for select using (profil_id = auth.uid() or public.est_admin());
create policy partenaires_inscrire on public.partenaires for insert with check (
  profil_id = auth.uid() and statut_validation = 'en_attente' and not en_ligne);
create policy partenaires_modifier on public.partenaires for update using (profil_id = auth.uid())
  with check (statut_validation = (select statut_validation from public.partenaires where profil_id = auth.uid()));
create policy partenaires_admin on public.partenaires for update using (public.est_admin());

create policy documents_lire on public.documents_partenaire for select
  using (partenaire_id = public.mon_partenaire_id() or public.est_admin());
create policy documents_ajouter on public.documents_partenaire for insert
  with check (partenaire_id = public.mon_partenaire_id() and statut = 'en_attente');

-- Adresses et appareils : les miens
create policy adresses_miennes on public.adresses for all using (profil_id = auth.uid()) with check (profil_id = auth.uid());
create policy appareils_miens on public.appareils for all using (profil_id = auth.uid()) with check (profil_id = auth.uid());

-- Courses : client, partenaire attribué, personne qui l'a saisie, admin. Aucune écriture directe.
create policy courses_lire on public.courses for select using (
  client_id = auth.uid() or saisie_par = auth.uid() or partenaire_id = public.mon_partenaire_id() or public.est_admin());
create policy offres_lire on public.offres for select using (partenaire_id = public.mon_partenaire_id() or public.est_admin());

-- Commandes (la logique arrive au sprint 9)
create policy commandes_lire on public.commandes for select using (
  client_id = auth.uid() or saisie_par = auth.uid() or partenaire_id = public.mon_partenaire_id() or public.est_admin());
create policy lignes_lire on public.lignes_commande for select using (
  exists (select 1 from public.commandes c where c.id = commande_id
          and (c.client_id = auth.uid() or c.saisie_par = auth.uid() or c.partenaire_id = public.mon_partenaire_id() or public.est_admin())));

-- Argent
create policy paiements_lire on public.paiements for select using (
  public.est_admin()
  or exists (select 1 from public.courses c where c.id = course_id and c.client_id = auth.uid())
  or exists (select 1 from public.commandes c where c.id = commande_id and c.client_id = auth.uid()));
create policy portefeuille_lire on public.portefeuilles for select using (partenaire_id = public.mon_partenaire_id() or public.est_admin());
create policy mouvements_lire on public.mouvements for select using (
  public.est_admin() or exists (select 1 from public.portefeuilles p where p.id = portefeuille_id and p.partenaire_id = public.mon_partenaire_id()));

-- Suivi
create policy notes_lire on public.notes for select using (auteur_id = auth.uid() or cible_id = auth.uid() or public.est_admin());
create policy reclamations_lire on public.reclamations for select using (auteur_id = auth.uid() or public.est_admin());
create policy reclamations_creer on public.reclamations for insert with check (auteur_id = auth.uid() and statut = 'ouverte');
create policy evenements_admin on public.evenements for select using (public.est_admin());

-- Droits de base des rôles Supabase
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant execute on all functions in schema public to authenticated;
revoke execute on function public.attribution_interne(uuid) from authenticated, anon, public;
revoke execute on function public.creer_course_interne(uuid, geography, geography, integer, integer, text, text,
  public.mode_paiement, text, public.canal_commande, uuid) from authenticated, anon, public;
revoke execute on function public.relancer_toutes_les_attributions() from authenticated, anon, public;
