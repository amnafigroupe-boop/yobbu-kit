-- Données de test pour le développement local. NE JAMAIS charger en production.

-- Zone d'exemple : Médina / Plateau (Dakar), contour simplifié
insert into public.zones (id, nom, perimetre) values
('00000000-0000-0000-0000-00000000a001', 'Médina – Plateau (exemple)',
 st_geogfromtext('POLYGON((-17.4650 14.6550, -17.4150 14.6550, -17.4150 14.7050, -17.4650 14.7050, -17.4650 14.6550))'));

insert into public.grilles_tarifaires (zone_id, service, prix_base, prix_km, prix_minute, prix_minimum, taux_commission) values
('00000000-0000-0000-0000-00000000a001', 'transport', 300, 150, 0, 500, 0.12),
('00000000-0000-0000-0000-00000000a001', 'livraison', 500, 100, 0, 700, 0.15);

insert into public.restaurants (id, zone_id, nom, telephone, whatsapp, position, ouvert) values
('00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000a001', 'Chez Fatou (exemple)',
 '+221770000001', '+221770000001', public.point(-17.4440, 14.6830), true);

insert into public.plats (restaurant_id, nom, prix, photo_url) values
('00000000-0000-0000-0000-00000000b001', 'Thiéboudienne', 2500, 'plats/thieboudienne.jpg'),
('00000000-0000-0000-0000-00000000b001', 'Yassa poulet', 2000, 'plats/yassa.jpg'),
('00000000-0000-0000-0000-00000000b001', 'Mafé', 2000, 'plats/mafe.jpg');
