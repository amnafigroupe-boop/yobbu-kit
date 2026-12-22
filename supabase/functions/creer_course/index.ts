// POST { depart, arrivee, depart_texte?, arrivee_texte?, mode?, cle } → la course créée
// Le client est celui du jeton de connexion. La clé évite les doublons si le réseau coupe (ENF-08).
import { createClient } from "npm:@supabase/supabase-js@2";
import { json, lirePoint, trajetEstime } from "../_shared/outils.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return json("ok");
  try {
    const c = await req.json();
    const depart = lirePoint(c.depart, "depart");
    const arrivee = lirePoint(c.arrivee, "arrivee");
    const t = trajetEstime(depart, arrivee);
    const supabase = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, {
      global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
    });
    const { data, error } = await supabase.rpc("creer_course", {
      dep_lon: depart.lon, dep_lat: depart.lat, arr_lon: arrivee.lon, arr_lat: arrivee.lat,
      distance_m: t.distance_m, duree_s: t.duree_s,
      depart_texte: c.depart_texte ?? null, arrivee_texte: c.arrivee_texte ?? null,
      mode: c.mode ?? "especes", cle: c.cle ?? null,
    });
    if (error) return json({ erreur: error.message }, 400);
    return json(data);
  } catch (e) {
    return json({ erreur: (e as Error).message }, 400);
  }
});
