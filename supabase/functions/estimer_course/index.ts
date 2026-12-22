// POST { depart: {lon, lat}, arrivee: {lon, lat} } → { prix, distance_m, duree_s }
// Le prix vient toujours de la base (même règle que la création de course).
import { createClient } from "npm:@supabase/supabase-js@2";
import { json, lirePoint, trajetEstime, type Point } from "../_shared/outils.ts";

async function trajet(a: Point, b: Point) {
  const osrm = Deno.env.get("OSRM_URL");
  if (!osrm) return trajetEstime(a, b);
  const r = await fetch(`${osrm}/route/v1/driving/${a.lon},${a.lat};${b.lon},${b.lat}?overview=false`);
  const d = await r.json();
  return { distance_m: Math.round(d.routes[0].distance), duree_s: Math.round(d.routes[0].duration) };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return json("ok");
  try {
    const corps = await req.json();
    const depart = lirePoint(corps.depart, "depart");
    const arrivee = lirePoint(corps.arrivee, "arrivee");
    const supabase = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, {
      global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
    });
    const t = await trajet(depart, arrivee);
    const { data, error } = await supabase.rpc("prix_pour", {
      dep_lon: depart.lon, dep_lat: depart.lat, distance_m: t.distance_m, duree_s: t.duree_s,
    });
    if (error) return json({ erreur: error.message }, 400);
    return json({ prix: data, ...t });
  } catch (e) {
    return json({ erreur: (e as Error).message }, 400);
  }
});
