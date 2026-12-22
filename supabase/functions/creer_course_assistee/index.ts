// Commande assistée (EF-ACC-06, CU-14) : un agent Yobbu ou un relais commande pour un client
// qui a appelé, envoyé un vocal WhatsApp ou qui est venu à la boutique.
// POST { telephone, nom?, langue?, depart, arrivee, depart_texte?, arrivee_texte?, canal: "telephone" | "whatsapp" }
//
// 1. Vérifie que l'appelant est un agent ou un relais actif.
// 2. Retrouve le client par son numéro, ou lui crée un compte (il pourra se connecter plus tard par SMS).
// 3. Crée la course AU NOM de l'appelant (auth.uid() = agent ou relais) pour garder qui l'a saisie.
// 4. Envoie au client un SMS avec le prix en chiffres. L'agent rappelle ensuite le client pour confirmer.
import { createClient } from "npm:@supabase/supabase-js@2";
import { json, lirePoint, normaliserTelephone, smsConfirmation, trajetEstime, type Langue } from "../_shared/outils.ts";

async function envoyerSms(telephone: string, texte: string) {
  const url = Deno.env.get("SMS_API_URL");
  if (!url) {
    console.log(`[SMS non envoyé, pas de fournisseur configuré] ${telephone} : ${texte}`);
    return;
  }
  await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json", Authorization: `Bearer ${Deno.env.get("SMS_API_KEY")}` },
    body: JSON.stringify({ to: telephone, message: texte }),
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return json("ok");
  try {
    const c = await req.json();
    const telephone = normaliserTelephone(String(c.telephone ?? ""));
    const depart = lirePoint(c.depart, "depart");
    const arrivee = lirePoint(c.arrivee, "arrivee");
    const langue: Langue = c.langue === "fr" ? "fr" : "wo";

    const url = Deno.env.get("SUPABASE_URL")!;
    const appelant = createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, {
      global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
    });
    // La clé service_role reste sur le serveur : elle n'est JAMAIS dans une application.
    const admin = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

    const { data: autorise } = await appelant.rpc("peut_assister");
    if (!autorise) return json({ erreur: "non_autorise" }, 403);

    // Retrouver ou créer le client
    let { data: client } = await admin.from("profils").select("id, langue").eq("telephone", telephone).maybeSingle();
    if (!client) {
      const { data: cree, error } = await admin.auth.admin.createUser({ phone: telephone, phone_confirm: true });
      if (error || !cree.user) return json({ erreur: error?.message ?? "creation_client" }, 400);
      await admin.from("profils").update({ nom: c.nom ?? "Client Yobbu", langue }).eq("id", cree.user.id);
      client = { id: cree.user.id, langue };
    }

    const t = trajetEstime(depart, arrivee);
    const { data: course, error } = await appelant.rpc("creer_course_pour", {
      p_client: client.id, dep_lon: depart.lon, dep_lat: depart.lat, arr_lon: arrivee.lon, arr_lat: arrivee.lat,
      distance_m: t.distance_m, duree_s: t.duree_s,
      depart_texte: c.depart_texte ?? null, arrivee_texte: c.arrivee_texte ?? null,
      canal: c.canal === "whatsapp" ? "whatsapp" : "telephone", cle: c.cle ?? null,
    });
    if (error) return json({ erreur: error.message }, 400);

    await envoyerSms(telephone, smsConfirmation(course.prix_estime, client.langue as Langue));
    return json(course);
  } catch (e) {
    return json({ erreur: (e as Error).message }, 400);
  }
});
