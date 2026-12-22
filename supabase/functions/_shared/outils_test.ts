import assert from "node:assert/strict";
import { distanceMetres, formaterMontant, normaliserTelephone, smsConfirmation, trajetEstime } from "./outils.ts";

Deno.test("distance Sandaga → Place de l'Indépendance ≈ 600 m", () => {
  const d = distanceMetres({ lon: -17.4377, lat: 14.6694 }, { lon: -17.4318, lat: 14.6681 });
  assert.ok(d > 550 && d < 700, `distance = ${d}`);
});

Deno.test("trajet estimé : ×1,3 et 20 km/h", () => {
  const t = trajetEstime({ lon: -17.45, lat: 14.68 }, { lon: -17.43, lat: 14.69 });
  assert.ok(t.distance_m > 2900 && t.distance_m < 3300);
  assert.equal(t.duree_s, Math.round(t.distance_m / (20000 / 3600)));
});

Deno.test("numéros sénégalais normalisés", () => {
  assert.equal(normaliserTelephone("77 123 45 67"), "+221771234567");
  assert.equal(normaliserTelephone("00221 76 123 45 67"), "+221761234567");
  assert.equal(normaliserTelephone("+221 33 821 00 00"), "+221338210000");
  assert.throws(() => normaliserTelephone("12345"), /telephone_invalide/);
});

Deno.test("montants avec espaces", () => {
  assert.equal(formaterMontant(750), "750");
  assert.equal(formaterMontant(12500), "12 500");
});

Deno.test("SMS de confirmation : prix en chiffres, en wolof et en français", () => {
  assert.match(smsConfirmation(1250, "wo"), /1 250 FCFA/);
  assert.match(smsConfirmation(1250, "fr"), /1 250 FCFA/);
  assert.ok(smsConfirmation(1250, "wo").length <= 160, "un seul SMS");
});
