-- item_hero_synergies: which counter items fit the player's OWN hero.
--
-- Source: buildlocker.gg "Common Eternus Items" pages, which show how often the top 2% of
-- ranked players (Ascendant II and up, about 10k matches per hero, this season) end a game
-- with each item on each hero. Collected on 2026-12-16.
--
-- Strength comes from that buy rate:
--   3 = bought in 60%+ of games  (Core for that hero)
--   2 = bought in 30-59%         (Frequent)
--   1 = bought in 15-29%         (Sometimes)
--   no row under 15%
--
-- A synergy is a bonus on items that already counter the enemies; it never adds an item by itself.
-- Note: "Bullet Vest" in our seed is called "Battle Vest" in the game and on buildlocker.
--
-- Run this after seed.sql, on the local database AND on Neon.
-- Expected: INSERT 0 74. A lower number means a name doesn't match the seed.

INSERT INTO item_hero_synergies (item_id, hero_id, synergy_strength, reason)
SELECT i.id, h.id, v.strength, v.reason
FROM (VALUES
    ('Bullet Vest',        'Abrams',     3, 'Top players buy it in 60% of Abrams games'),
    ('Spirit Resilience',  'Abrams',     2, 'Top players buy it in 58% of Abrams games'),
    ('Phantom Strike',     'Abrams',     2, 'Top players buy it in 55% of Abrams games, his most common late-game catch tool'),
    ('Dispel Magic',       'Abrams',     1, 'Top players buy it in 26% of Abrams games'),
    ('Debuff Reducer',     'Abrams',     1, 'Top players buy it in 21% of Abrams games'),

    ('Bullet Vest',        'Venator',    3, 'Top players buy it in 76% of Venator games'),
    ('Spirit Resilience',  'Venator',    3, 'Top players buy it in 68% of Venator games'),
    ('Enduring Speed',     'Venator',    2, 'Top players buy it in 58% of Venator games, making up for his low mobility'),
    ('Weakening Headshot', 'Venator',    2, 'Top players buy it in 31% of Venator games'),
    ('Debuff Reducer',     'Venator',    1, 'Top players buy it in 27% of Venator games'),
    ('Slowing Bullets',    'Venator',    1, 'Top players buy it in 24% of Venator games'),

    ('Tankbuster',         'Grey Talon', 3, 'Top players buy it in 87% of Grey Talon games'),
    ('Enchanter''s Emblem','Grey Talon', 2, 'Top players buy it in 49% of Grey Talon games'),
    ('Bullet Vest',        'Grey Talon', 2, 'Top players buy it in 31% of Grey Talon games'),
    ('Reactive Barrier',   'Grey Talon', 1, 'Top players buy it in 19% of Grey Talon games'),
    ('Counterspell',       'Grey Talon', 1, 'Top players buy it in 29% of Grey Talon games'),

    ('Tankbuster',         'Lash',       3, 'Top players buy it in 84% of Lash games'),
    ('Healbane',           'Lash',       2, 'Top players buy it in 41% of Lash games'),
    ('Dispel Magic',       'Lash',       2, 'Top players buy it in 40% of Lash games'),
    ('Bullet Vest',        'Lash',       1, 'Top players buy it in 25% of Lash games'),
    ('Debuff Reducer',     'Lash',       1, 'Top players buy it in 22% of Lash games'),
    ('Enchanter''s Emblem','Lash',       1, 'Top players buy it in 20% of Lash games'),

    ('Enduring Speed',     'Victor',     3, 'Top players buy it in 86% of Victor games'),
    ('Healbane',           'Victor',     1, 'Top players buy it in 27% of Victor games'),
    ('Spirit Resilience',  'Victor',     1, 'Top players buy it in 25% of Victor games'),
    ('Plated Armor',       'Victor',     1, 'Top players buy it in 15% of Victor games'),

    ('Healbane',           'Shiv',       3, 'Top players buy it in 84% of Shiv games'),
    ('Bullet Vest',        'Shiv',       3, 'Top players buy it in 73% of Shiv games'),
    ('Dispel Magic',       'Shiv',       3, 'Top players buy it in 67% of Shiv games'),
    ('Decay',              'Shiv',       3, 'Top players buy it in 62% of Shiv games'),
    ('Spirit Resilience',  'Shiv',       2, 'Top players buy it in 53% of Shiv games'),
    ('Enchanter''s Emblem','Shiv',       1, 'Top players buy it in 28% of Shiv games'),
    ('Debuff Reducer',     'Shiv',       1, 'Top players buy it in 22% of Shiv games'),
    ('Plated Armor',       'Shiv',       1, 'Top players buy it in 20% of Shiv games'),
    ('Counterspell',       'Shiv',       1, 'Top players buy it in 23% of Shiv games'),

    ('Enduring Speed',     'Calico',     2, 'Top players buy it in 52% of Calico games'),
    ('Dispel Magic',       'Calico',     2, 'Top players buy it in 50% of Calico games'),
    ('Slowing Hex',        'Calico',     1, 'Top players buy it in 16% of Calico games'),

    ('Bullet Vest',        'Haze',       2, 'Top players buy it in 51% of Haze games'),
    ('Enduring Speed',     'Haze',       2, 'Top players buy it in 37% of Haze games'),
    ('Slowing Hex',        'Haze',       1, 'Top players buy it in 27% of Haze games'),
    ('Spirit Resilience',  'Haze',       1, 'Top players buy it in 22% of Haze games'),
    ('Enchanter''s Emblem','Haze',       1, 'Top players buy it in 20% of Haze games'),
    ('Weakening Headshot', 'Haze',       1, 'Top players buy it in 18% of Haze games'),
    ('Toxic Bullets',      'Haze',       1, 'Top players buy it in 15% of Haze games'),

    ('Dispel Magic',       'Holliday',   2, 'Top players buy it in 56% of Holliday games'),
    ('Bullet Vest',        'Holliday',   2, 'Top players buy it in 48% of Holliday games'),
    ('Tankbuster',         'Holliday',   2, 'Top players buy it in 30% of Holliday games'),
    ('Weakening Headshot', 'Holliday',   1, 'Top players buy it in 22% of Holliday games'),
    ('Healbane',           'Holliday',   1, 'Top players buy it in 18% of Holliday games'),
    ('Counterspell',       'Holliday',   1, 'Top players buy it in 20% of Holliday games'),

    ('Enduring Speed',     'Bebop',      3, 'Top players buy it in 68% of Bebop games'),
    ('Spirit Resilience',  'Bebop',      2, 'Top players buy it in 59% of Bebop games'),
    ('Slowing Hex',        'Bebop',      2, 'Top players buy it in 59% of Bebop games'),
    ('Bullet Vest',        'Bebop',      2, 'Top players buy it in 47% of Bebop games'),

    ('Healbane',           'Celeste',    3, 'Top players buy it in 73% of Celeste games'),
    ('Spirit Shielding',   'Celeste',    3, 'Top players buy it in 66% of Celeste games'),
    ('Tankbuster',         'Celeste',    2, 'Top players buy it in 45% of Celeste games'),
    ('Weapon Shielding',   'Celeste',    2, 'Top players buy it in 33% of Celeste games'),
    ('Plated Armor',       'Celeste',    1, 'Top players buy it in 18% of Celeste games'),
    ('Reactive Barrier',   'Celeste',    1, 'Top players buy it in 15% of Celeste games'),
    ('Dispel Magic',       'Celeste',    1, 'Top players buy it in 15% of Celeste games'),
    ('Counterspell',       'Celeste',    1, 'Top players buy it in 20% of Celeste games'),

    ('Tankbuster',         'Mina',       3, 'Top players buy it in 97% of Mina games'),
    ('Dispel Magic',       'Mina',       3, 'Top players buy it in 92% of Mina games'),
    ('Toxic Bullets',      'Mina',       2, 'Top players buy it in 47% of Mina games'),
    ('Reactive Barrier',   'Mina',       2, 'Top players buy it in 30% of Mina games'),
    ('Spirit Shielding',   'Mina',       1, 'Top players buy it in 26% of Mina games'),

    ('Counterspell',       'Vindicta',   3, 'Top players buy it in 68% of Vindicta games, protecting a squishy carry from enemy abilities'),
    ('Enduring Speed',     'Vindicta',   2, 'Top players buy it in 35% of Vindicta games'),
    ('Bullet Vest',        'Vindicta',   1, 'Top players buy it in 29% of Vindicta games'),
    ('Healbane',           'Vindicta',   1, 'Top players buy it in 22% of Vindicta games'),
    ('Enchanter''s Emblem','Vindicta',   1, 'Top players buy it in 16% of Vindicta games'),
    ('Dispel Magic',       'Vindicta',   1, 'Top players buy it in 16% of Vindicta games')
) AS v(item, hero, strength, reason)
JOIN items  i ON i.name = v.item
JOIN heroes h ON h.name = v.hero;
