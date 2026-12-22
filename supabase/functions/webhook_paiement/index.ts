// Squelette (sprint 8) : reçoit la confirmation de paiement de Wave ou Orange Money.
// Règle d'or : on ne croit un paiement que si la signature est valide (ENF-15).
import { createClient } from "npm:@supabase/supabase-js@2";
import { json } from "../_shared/outils.ts";

async function signatureValide(corps: string, signature: string | null): Promise<boolean> {
  const secret = Deno.env.get("WEBHOOK_SECRET");
  if (!secret || !signature) return false;
  const cle = await crypto.subtle.importKey("raw", new TextEncoder().encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  const sig = await crypto.subtle.sign("HMAC", cle, new TextEncoder().encode(corps));
  const hex = [...new Uint8Array(sig)].map((b) => b.toString(16).padStart(2, "0")).join("");
  return hex === signature;
}

Deno.serve(async (req) => {
  const corps = await req.text();
  if (!(await signatureValide(corps, req.headers.get("x-signature")))) return json({ erreur: "signature" }, 401);
  const evt = JSON.parse(corps);
  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  // À FAIRE au sprint 8 : adapter aux champs réels de Wave / Orange Money.
  const { error } = await admin.from("paiements")
    .update({ statut: evt.statut === "succes" ? "reussi" : "echoue" })
    .eq("reference_externe", evt.reference);
  if (error) return json({ erreur: error.message }, 500);
  return json({ ok: true });
});
