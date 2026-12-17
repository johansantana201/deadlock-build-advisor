-- Adds Counterspell to a database that was seeded BEFORE it was in seed.sql (e.g. Neon).
-- Safe to run more than once: ON CONFLICT DO NOTHING skips rows that already exist,
-- thanks to the UNIQUE constraints on items(name) and item_threat_relationships(item_id, threat_id).

INSERT INTO items (name, cost)
VALUES ('Counterspell', 3200)
ON CONFLICT (name) DO NOTHING;

INSERT INTO item_threat_relationships (item_id, threat_id, effectiveness, reason)
SELECT i.id, t.id, v.effectiveness, v.reason
FROM (VALUES
    ('Counterspell', 'Spirit Burst', 3, 'A well-timed activation blocks the enemy''s abilities, cancelling a spirit combo'),
    ('Counterspell', 'Hard Crowd Control', 2, 'Blocks ability-based stuns and displacements if timed before they land'),
    ('Counterspell', 'Soft Crowd Control', 1, 'Can block an ability that slows or silences, but only during the short activation')
) AS v(item_name, threat_name, effectiveness, reason)
JOIN items i ON i.name = v.item_name
JOIN threats t ON t.name = v.threat_name
ON CONFLICT (item_id, threat_id) DO NOTHING;
