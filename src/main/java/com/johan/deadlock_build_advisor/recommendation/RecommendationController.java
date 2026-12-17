package com.johan.deadlock_build_advisor.recommendation;

import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api")
public class RecommendationController {

	// Same scoring as db/queries/recommend_items.sql, but returns one row per reason
	// (with the item's total score on every row) so the page can show each reason separately.
	// Synergy rows (my own hero) add to the score, but an item is only listed if it
	// counters the enemies on its own (counter_score > 0).
	private static final String RECOMMEND_SQL = """
			SELECT item, cost, hero, reason, points, kind, score
			FROM (
				SELECT i.name AS item,
				       i.cost,
				       c.hero, c.reason, c.points, c.kind,
				       SUM(c.points) OVER (PARTITION BY i.id) AS score,
				       SUM(CASE WHEN c.kind = 'synergy' THEN 0 ELSE c.points END)
				           OVER (PARTITION BY i.id) AS counter_score
				FROM (
					SELECT itr.item_id, h.name AS hero, t.name AS reason,
					       itr.effectiveness AS points, 'threat' AS kind
					FROM heroes h
					JOIN hero_threats ht ON ht.hero_id = h.id
					JOIN threats t ON t.id = ht.threat_id
					JOIN item_threat_relationships itr ON itr.threat_id = t.id
					WHERE h.name IN (:enemies)

					UNION ALL

					SELECT m.item_id, h.name AS hero, m.reason,
					       m.modifier AS points, 'matchup' AS kind
					FROM item_hero_modifiers m
					JOIN heroes h ON h.id = m.hero_id
					WHERE h.name IN (:enemies)

					UNION ALL

					SELECT s.item_id, h.name AS hero, s.reason,
					       s.synergy_strength AS points, 'synergy' AS kind
					FROM item_hero_synergies s
					JOIN heroes h ON h.id = s.hero_id
					WHERE h.name = :myHero
				) c
				JOIN items i ON i.id = c.item_id
			) ranked
			WHERE counter_score > 0 AND score > 0
			ORDER BY score DESC, cost ASC, item, kind = 'synergy', hero, points DESC
			""";

	private final NamedParameterJdbcTemplate jdbc;

	public RecommendationController(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	// Example: GET /api/recommendations?enemies=Grey Talon,Vindicta&myHero=Mina
	// myHero is optional; without it there are no synergy rows and the scores are the same as before
	@GetMapping("/recommendations")
	public List<Recommendation> recommend(@RequestParam List<String> enemies,
			@RequestParam(required = false) String myHero) {
		// Map.of() can't hold null, so the parameters go in a MapSqlParameterSource.
		// myHero is given an explicit type so PostgreSQL accepts it even when it's null.
		MapSqlParameterSource params = new MapSqlParameterSource()
				.addValue("enemies", enemies)
				.addValue("myHero", myHero, Types.VARCHAR);

		// Rows arrive already ranked; group them by item while keeping that order
		Map<String, Recommendation> byItem = new LinkedHashMap<>();
		jdbc.query(RECOMMEND_SQL, params, row -> {
			int cost = row.getInt("cost");
			int score = row.getInt("score");
			Recommendation recommendation = byItem.computeIfAbsent(row.getString("item"),
					item -> new Recommendation(item, cost, score, new ArrayList<>()));
			recommendation.reasons().add(new Reason(
					row.getString("hero"),
					row.getString("reason"),
					row.getInt("points"),
					row.getString("kind")));
		});
		return new ArrayList<>(byItem.values());
	}
}
