// Outils partagés par les fonctions serveur. Sans dépendance : faciles à tester.

export type Point = { lon: number; lat: number };
export type Langue = "fr" | "wo";

/** Distance à vol d'oiseau en mètres (formule de haversine). */
export function distanceMetres(a: Point, b: Point): number {
  const R = 6371000;
  const rad = (d: number) => (d * Math.PI) / 180;
  const dLat = rad(b.lat - a.lat);
  const dLon = rad(b.lon - a.lon);
  const h = Math.sin(dLat / 2) ** 2 +
    Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLon / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(h));
}

/**
 * Trajet estimé sans serveur d'itinéraire : vol d'oiseau × 1,3 pour suivre les rues,
 * à 20 km/h de moyenne en ville. Remplacé par OSRM quand la variable OSRM_URL existe.
 */
export function trajetEstime(a: Point, b: Point): { distance_m: number; duree_s: number } {
  const distance_m = Math.round(distanceMetres(a, b) * 1.3);
  const duree_s = Math.round(distance_m / (20000 / 3600));
  return { distance_m, duree_s };
}

/** Met un numéro sénégalais au format international : « 77 123 45 67 » → « +221771234567 ». */
export function normaliserTelephone(brut: string): string {
  let n = brut.replace(/[\s.\-()]/g, "");
  if (n.startsWith("00")) n = "+" + n.slice(2);
  if (!n.startsWith("+")) n = n.startsWith("221") ? "+" + n : "+221" + n;
  if (!/^\+221(7[05-8]|3[03])\d{7}$/.test(n)) throw new Error("telephone_invalide");
  return n;
}

/** Écrit un montant avec des espaces entre les milliers : 12500 → « 12 500 ». */
export function formaterMontant(fcfa: number): string {
  return Math.round(fcfa).toString().replace(/\B(?=(\d{3})+(?!\d))/g, " ");
}

/**
 * SMS de confirmation d'une commande assistée (EF-ACC-06).
 * Court, avec le prix en chiffres : même une personne qui ne lit pas reconnaît les chiffres
 * et peut faire lire le message. Il est toujours suivi d'un appel de confirmation.
 */
export function smsConfirmation(prix: number, langue: Langue): string {
  const p = formaterMontant(prix);
  return langue === "wo"
    ? `Yobbu: sa moto ngi ñëw. Njeg bi: ${p} FCFA. Dawalkat bi dina la woo.`
    : `Yobbu : votre moto arrive. Prix : ${p} FCFA. Le chauffeur va vous appeler.`;
}

/** Réponse JSON avec les en-têtes CORS. */
export function json(corps: unknown, statut = 200): Response {
  return new Response(JSON.stringify(corps), {
    status: statut,
    headers: {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
    },
  });
}

/** Lit un point { lon, lat } dans le corps d'une requête, ou lève une erreur claire. */
export function lirePoint(v: unknown, nom: string): Point {
  const p = v as Partial<Point> | null;
  if (!p || typeof p.lon !== "number" || typeof p.lat !== "number") throw new Error(`${nom}_invalide`);
  return { lon: p.lon, lat: p.lat };
}
