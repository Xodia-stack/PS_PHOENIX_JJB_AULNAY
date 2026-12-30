-- ===============================================================
-- DONNÉES DE TEST : développement uniquement
-- Ne jamais lancer ce script en production.
-- À lancer juste après phoenix-db/schema.sql, sur des tables vides :
--   psql -U ps_phoenix_user -d ps_phoenix -v ON_ERROR_STOP=1 -f phoenix-db/seed.sql
-- Personnes, tarifs et horaires inventés. Emails en .test, jamais distribués.
-- Mot de passe de tous les comptes : Tatami-Test-93!
-- Les dates partent du jour où le script est lancé.
-- ===============================================================

BEGIN;

INSERT INTO users (first_name, last_name, email, password_hash, role, status, weight_class, created_at)
SELECT v.first_name, v.last_name, v.email,
       '$2a$10$aocChNtfy7K7.ZAMxleI6.md6OBWKD/NyDENqGJhHxrumB2ou1ldK',
       v.role, v.status, v.weight_class, now() - v.age * INTERVAL '1 day'
FROM (VALUES
    ('Alex',   'Admin',   'admin@psphoenix.test',  'ADMIN',  'ACTIVE',   NULL,      400),
    ('Lina',   'Moreau',  'lina@psphoenix.test',   'MEMBER', 'ACTIVE',   'Plume',   300),
    ('Karim',  'Benali',  'karim@psphoenix.test',  'MEMBER', 'ACTIVE',   'Moyen',   280),
    ('Thomas', 'Leroy',   'thomas@psphoenix.test', 'MEMBER', 'ACTIVE',   'Lourd',   200),
    ('Awa',    'Diallo',  'awa@psphoenix.test',    'MEMBER', 'ACTIVE',   'Léger',   150),
    ('Hugo',   'Petit',   'hugo@psphoenix.test',   'MEMBER', 'ACTIVE',   'Moyen',    60),
    ('Inès',   'Garcia',  'ines@psphoenix.test',   'MEMBER', 'PENDING',  NULL,        1),  -- à valider (US26)
    ('Marc',   'Fournier','marc@psphoenix.test',   'MEMBER', 'DISABLED', 'Lourd',   350)   -- ne peut plus réserver
) AS v (first_name, last_name, email, role, status, weight_class, age);

-- Historique des ceintures
INSERT INTO user_belts (user_id, belt_id, obtained_on)
SELECT u.id, b.id, CURRENT_DATE - v.days
FROM (VALUES
    ('lina@psphoenix.test',   'white', 1500), ('lina@psphoenix.test',   'blue', 700), ('lina@psphoenix.test', 'purple', 90),
    ('karim@psphoenix.test',  'white', 1100), ('karim@psphoenix.test',  'blue', 300),
    ('thomas@psphoenix.test', 'white',  900), ('thomas@psphoenix.test', 'blue', 120),
    ('awa@psphoenix.test',    'white',  150),
    ('hugo@psphoenix.test',   'white',   60),
    ('marc@psphoenix.test',   'white',  350)
) AS v (email, color, days)
JOIN users u ON u.email = v.email
JOIN belts b ON b.color = v.color;

INSERT INTO coaches (belt_id, first_name, last_name, specialty, bio, is_visible)
SELECT b.id, v.first_name, v.last_name, v.specialty, v.bio, v.is_visible
FROM (VALUES
    ('black', 'Rafael', 'Exemple', 'Passage de garde', 'Professeur fictif, encadre les cours tous niveaux.', TRUE),
    ('brown', 'Sonia',  'Exemple', 'Garde et balayages', 'Professeure fictive, encadre les débutants.',     TRUE),
    ('brown', 'Yann',   'Exemple', 'Contrôles au sol',  'Fiche masquée, invisible sur le site.',             FALSE)
) AS v (color, first_name, last_name, specialty, bio, is_visible)
JOIN belts b ON b.color = v.color;

-- Horaire type de la semaine
INSERT INTO courses (coach_id, weekday, start_time, end_time, level, capacity, is_active)
SELECT c.id, v.weekday, v.start_time::TIME, v.end_time::TIME, v.level, v.capacity, v.is_active
FROM (VALUES
    ('Sonia',  1, '19:00', '20:30', 'BEGINNER', 20, TRUE),
    ('Rafael', 3, '20:00', '21:30', 'ALL',      25, TRUE),
    ('Rafael', 5, '19:30', '21:00', 'ADVANCED', 15, TRUE),
    ('Sonia',  6, '10:00', '12:00', 'ALL',      30, TRUE),
    ('Rafael', 2, '12:15', '13:15', 'ALL',      12, FALSE)  -- créneau arrêté
) AS v (coach, weekday, start_time, end_time, level, capacity, is_active)
JOIN coaches c ON c.first_name = v.coach;

-- Séances des deux semaines passées et des deux semaines à venir
INSERT INTO sessions (course_id, coach_id, starts_at, ends_at, level, capacity)
SELECT c.id, c.coach_id,
       (d::DATE + c.start_time) AT TIME ZONE 'Europe/Paris',
       (d::DATE + c.end_time)   AT TIME ZONE 'Europe/Paris',
       c.level, c.capacity
FROM courses c
JOIN generate_series(CURRENT_DATE - 14, CURRENT_DATE + 14, INTERVAL '1 day') AS d
  ON EXTRACT(ISODOW FROM d) = c.weekday
WHERE c.is_active;

-- Séance ponctuelle de 3 places, complète plus bas (US17)
INSERT INTO sessions (coach_id, starts_at, ends_at, level, capacity)
SELECT id,
       (CURRENT_DATE + 5 + TIME '14:00') AT TIME ZONE 'Europe/Paris',
       (CURRENT_DATE + 5 + TIME '16:00') AT TIME ZONE 'Europe/Paris',
       'ALL', 3
FROM coaches WHERE first_name = 'Rafael';

-- Séances passées : 1 inscrit sur 4 noté absent
INSERT INTO bookings (user_id, session_id, booked_at, attended)
SELECT u.id, s.id, s.starts_at - INTERVAL '2 days', (u.id + s.id) % 4 <> 0
FROM sessions s
JOIN users u ON u.role = 'MEMBER' AND u.status = 'ACTIVE'
WHERE s.ends_at < now() AND s.level <> 'ADVANCED';

-- Séances à venir : environ la moitié des adhérents
INSERT INTO bookings (user_id, session_id, booked_at)
SELECT u.id, s.id, now() - INTERVAL '1 hour'
FROM sessions s
JOIN users u ON u.role = 'MEMBER' AND u.status = 'ACTIVE'
WHERE s.starts_at > now() AND s.course_id IS NOT NULL
  AND s.level <> 'ADVANCED' AND (u.id + s.id) % 2 = 0;

-- La séance ponctuelle est complète : 3 inscrits pour 3 places
INSERT INTO bookings (user_id, session_id, booked_at)
SELECT u.id, s.id, now() - INTERVAL '1 hour'
FROM sessions s
JOIN users u ON u.email IN ('lina@psphoenix.test', 'karim@psphoenix.test', 'thomas@psphoenix.test')
WHERE s.course_id IS NULL;

-- Une séance à venir annulée, avec ses inscrits (US38)
UPDATE sessions SET status = 'CANCELLED'
WHERE id = (SELECT s.id FROM sessions s JOIN courses c ON c.id = s.course_id
            WHERE c.weekday = 3 AND s.starts_at > now() + INTERVAL '6 days'
            ORDER BY s.starts_at LIMIT 1);

INSERT INTO articles (category_id, author_id, title, slug, content, status, published_at, created_at)
SELECT c.id, u.id, v.title, v.slug, v.content, v.status,
       CASE WHEN v.status = 'PUBLISHED' THEN now() - v.days * INTERVAL '1 day' END,
       now() - (v.days + 1) * INTERVAL '1 day'
FROM (VALUES
    ('actus',              'Reprise des cours',               'reprise-des-cours',               'Article de test : les cours reprennent lundi.',                'PUBLISHED', 20),
    ('conseils-debutants', 'Bien préparer son premier cours', 'bien-preparer-son-premier-cours', 'Article de test : arrive dix minutes avant le début.',         'PUBLISHED', 10),
    ('competitions',       'Retour sur la compétition',       'retour-sur-la-competition',       'Article de test : résumé des combats du week-end.',            'PUBLISHED',  3),
    ('techniques',         'Sortir de la montée',             'sortir-de-la-montee',             'Article de test : brouillon, invisible pour les visiteurs.',   'DRAFT',      0)
) AS v (category, title, slug, content, status, days)
JOIN categories c ON c.slug = v.category
CROSS JOIN users u WHERE u.email = 'admin@psphoenix.test';

INSERT INTO comments (article_id, user_id, content, created_at, updated_at)
SELECT a.id, u.id, v.content, now() - v.days * INTERVAL '1 day',
       CASE WHEN v.edited THEN now() - v.days * INTERVAL '1 day' + INTERVAL '1 hour' END
FROM (VALUES
    ('reprise-des-cours',               'karim@psphoenix.test', 'À lundi !',                             19, FALSE),
    ('bien-preparer-son-premier-cours', 'hugo@psphoenix.test',  'Merci, ça m''a bien aidé.',              9, FALSE),
    ('bien-preparer-son-premier-cours', 'awa@psphoenix.test',   'Faut-il apporter une gourde ?',          8, TRUE),
    ('retour-sur-la-competition',       'lina@psphoenix.test',  'Bravo à tous les participants.',         2, FALSE)
) AS v (slug, email, content, days, edited)
JOIN articles a ON a.slug = v.slug
JOIN users u ON u.email = v.email;

INSERT INTO plans (name, price, duration_months, description, is_active, display_order) VALUES
    ('Mensuel (exemple)',        40.00,  1, 'Tous les cours, sans engagement.', TRUE,  1),
    ('Trimestriel (exemple)',   110.00,  3, 'Tous les cours.',                  TRUE,  2),
    ('Annuel (exemple)',        380.00, 12, 'Tous les cours, saison complète.', TRUE,  3),
    ('Ancienne formule (exemple)', 30.00, 1, 'Formule retirée du site.',         FALSE, 4);

INSERT INTO trial_requests (name, email, desired_date, message, status, created_at) VALUES
    ('Julie Test',  'julie@example.test',  CURRENT_DATE + 3, 'Je n''ai jamais fait de sport de combat.', 'NEW',       now() - INTERVAL '2 hours'),
    ('Mehdi Test',  'mehdi@example.test',  CURRENT_DATE + 6, NULL,                                       'NEW',       now() - INTERVAL '1 day'),
    ('Sarah Test',  'sarah@example.test',  CURRENT_DATE - 4, 'J''ai fait du judo pendant cinq ans.',     'PROCESSED', now() - INTERVAL '8 days');

INSERT INTO contact_messages (name, email, message, is_read, created_at) VALUES
    ('Paul Test',  'paul@example.test',  'Peut-on louer un kimono au club ?',        FALSE, now() - INTERVAL '3 hours'),
    ('Nadia Test', 'nadia@example.test', 'Y a-t-il des vestiaires avec douches ?',   TRUE,  now() - INTERVAL '5 days');

-- Lien de réinitialisation expiré : doit être refusé (US12)
INSERT INTO password_reset_tokens (user_id, token_hash, expires_at)
SELECT id, 'jeton-de-test-expire', now() - INTERVAL '1 day'
FROM users WHERE email = 'hugo@psphoenix.test';

COMMIT;
