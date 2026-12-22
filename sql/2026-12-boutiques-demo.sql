-- Deux boutiques de départ (prix imaginés, à modifier ensuite dans l'application)
-- 1) Remplace TON_EMAIL ci-dessous par l'e-mail de ton compte dans l'application.
do $$
declare
  uid uuid;
  s1 uuid;
  s2 uuid;
begin
  select id into uid from auth.users where lower(email) = lower('TON_EMAIL') limit 1;
  if uid is null then
    raise exception 'Compte introuvable : vérifie TON_EMAIL';
  end if;

  insert into public.shops (owner_id, name, category, subcategory, bio, email, address, accepts_appointments, status, verification_status)
  values (uid, 'Misswaxbeautycare', 'mode_couture', 'Tissus (Wax, etc.)',
    'Mode wax, couture sur mesure, coiffure et maquillage événementiel. Livraison Belgique et Europe.',
    'infosmisswax@gmail.com', 'Herzele, Belgique', true, 'approved', 'verified')
  returning id into s1;

  insert into public.products (shop_id, name, price, description, shipping_fee, category, quantity) values
    (s1, 'Pagne wax 6 yards', 45, 'Pagne wax de qualité, 6 yards, motifs au choix.', 6, 'Tissus', 20),
    (s1, 'Chemise homme en wax', 55, 'Chemise homme confectionnée en wax. Délai environ 1 mois.', 6, 'Vêtements', 10),
    (s1, 'Robe wax sur mesure', 95, 'Robe confectionnée sur mesure. Délai environ 1 mois.', 7, 'Vêtements', 10),
    (s1, 'Abaya wax', 85, 'Abaya confectionnée avec du tissu wax.', 7, 'Vêtements', 10),
    (s1, 'Tenue de deuil', 110, 'Tenue de deuil sur mesure.', 7, 'Vêtements', 5),
    (s1, 'Tenue de mariage coutumier', 180, 'Tenue de mariage coutumier sur mesure.', 8, 'Vêtements', 5),
    (s1, 'Veste ou chemise avec wax ajouté', 65, 'Wax appliqué sur une veste ou chemise existante.', 6, 'Vêtements', 10);

  insert into public.shops (owner_id, name, category, subcategory, bio, email, address, accepts_appointments, status, verification_status)
  values (uid, 'Miss Nyunge Digital Services', 'recrutement_emploi', 'Freelance / Services',
    'Création de sites web, boutiques en ligne, automatisation, marketing digital et formation. Clients en Belgique, RDC et Afrique.',
    'contact@missnyungedigitalservices.com', 'Belgique', true, 'approved', 'verified')
  returning id into s2;

  insert into public.products (shop_id, name, price, description, shipping_fee, category, quantity) values
    (s2, 'Pack Site vitrine (à partir de)', 1500, 'Site moderne, rapide et adapté au mobile.', 0, 'Services', 99),
    (s2, 'Pack E-commerce (à partir de)', 2800, 'Boutique en ligne Shopify ou WordPress avec paiement intégré.', 0, 'Services', 99),
    (s2, 'Automatisation et IA (à partir de)', 300, 'WhatsApp Business, e-mails, chatbots, assistants IA.', 0, 'Services', 99),
    (s2, 'Marketing digital (à partir de)', 250, 'Stratégie pour gagner en visibilité et attirer des clients.', 0, 'Services', 99),
    (s2, 'Identité de marque (à partir de)', 350, 'Message clair et visuels harmonisés.', 0, 'Services', 99),
    (s2, 'Formation digital et IA (à partir de)', 120, 'Coaching en marketing digital et en IA.', 0, 'Services', 99);
end $$;
