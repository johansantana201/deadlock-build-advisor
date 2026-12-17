# Deadlock Build Advisor

A web app for me, a newer Deadlock player, that ranks which items counter the enemy heroes I'm facing and explains why each one helps.

**Author:** Johan Santana · **Course:** CMP 464/343 Product 1, evolved in Product 3

## Demo

**Live:** https://deadlock-build-advisor.onrender.com

> It runs on a free server that sleeps after about 15 minutes without visitors, so the first visit can take up to a minute while it wakes up.

[▶ Watch the demo video (1 min)](docs/demo.mp4)

Picking Abrams, Grey Talon and Vindicta as enemies. Knockdown ranks first: both Grey Talon and Vindicta fly (+3 each), and a matchup modifier adds +3 because Vindicta's flight is her most important ability.

![Recommendations against Abrams, Grey Talon and Vindicta](docs/screenshots/recommendations.jpg)

## 1. About Me (the User)

I'm the player. Deadlock is the first MOBA game that I've played, so there are many things that are new and confusing to me, despite Deadlock looking somewhat similar to games I've played before.

**The last 3 times this happened:**

1. I laned against a Victor (high sustain hero) and lost that lane because he had too much effective HP.
2. I lost a game because the enemy Celeste was able to generate a substantial soul lead, because she always managed to escape.
3. I laned against a Venator and lost that lane because he was pumping out too much damage, and I was never able to approach him without losing a lot of health.

**What it costs me:**

- ⏱️ **Time:** A Deadlock match lasts around 30–35 minutes on average, so if I'm investing that much time into a match, I want to win.
- 🙂 **Joy:** It upsets me when I look back on a match I lost and realize there were items I could have bought earlier, or items I could have bought at all, that may have saved the game.

## 2. Problem Statement

> **When** I am losing a lane or struggling against specific enemies in Deadlock,
> **I struggle to** determine which items would best counter the problems I am experiencing,
> **which costs me** the opportunity to respond effectively during a match and can contribute to losing games after around 35 minutes of play.
> **This happens because** deciding which item to buy requires considering my hero, enemy heroes, their abilities, my current situation, and other factors at the same time.
> **Right now, I** either look through the shop myself or follow a general build from the community builder system, **but** neither approach specifically evaluates what counter item is most relevant to the situation currently occurring in my match.

**I'll know this is solved when:** I select the enemy heroes I am facing, and I can quickly identify several relevant counter items and understand why each one could help in my situation.

## 3. Existing Solutions

| What I use or tried | What it does well | Why it falls short *for me* |
|---|---|---|
| Looking through the shop myself for counters | Gives me access to all of the available items and lets me manually look for something that might solve my problem. | I have to remember what items do and manually connect their effects to the enemies and situation. That's hard to do quickly, since you need to buy fast during a match. |
| Following a build from the in-game community builder | Provides an established build path and shows which items are generally recommended for my hero. | A general/meta build doesn't account for the specific enemies or problems I'm facing. It tells me what is generally good, not what responds to my current situation. |
| Searching for counter information outside the game | Can teach me which items or strategies work against particular heroes. | It takes extra time and still requires me to work out how the information applies to my hero, the other enemies, and my specific problem. |

**The gap:** quickly seeing **which counter items are relevant to the current match and why**, rather than a general build.

## 4. Features & Benefits

| Feature | Benefit | MVP or Later? |
|---|---|---|
| Pick up to 6 enemy heroes from a hero grid, with a short description of each hero on hover | Tells the system which enemies I need to respond to, in a few clicks. | MVP (built) |
| A ranked list of counter items, with the reasons for each item grouped by enemy hero | Actionable options without manually comparing every item in the shop, and it teaches me *why* an item counters a hero. | MVP (built) |
| Each item's cost, with the cheaper item ranked first when two items tie | Helps me pick a counter I can afford sooner. | MVP (built) |
| Matchup modifiers: hero-specific exceptions to the general rules | Recommendations reflect real game knowledge, not just broad categories. | MVP (built) |
| Pick my own hero (optional) | Counter items that top players also buy on my hero rank higher, so the advice fits my build. | Product 3 (built) |
| Select the main problem I'm experiencing | Describe what's going wrong instead of relying only on enemy heroes. | Later |
| Enter my current items and souls | Skip items I already own and show what's affordable now. | Later |
| Live match tracking | Dynamically update the recommended items based on the match state | Later |

### MVP

- Pick the enemy heroes I'm facing (up to 6).
- Get a ranked list of counter items with the reason each one helps, grouped by enemy hero.
- See each item's cost, with the cheaper item first on a tie.

### Product 3

- Deployed online with Docker, Render and Neon.
- Optionally pick my own hero, so counter items that fit my hero rank higher.

### Later

- Select the main problem I'm having in the match
- Enter my current items and souls, to skip owned items and show what's affordable
- Heroes with more than one common build (e.g. weapon vs spirit Drifter)
- Every hero and item in the game (it currently covers 13 heroes and 24 items)
- An in-game overlay

### Not doing

- Machine learning or AI-generated recommendations. The scores are hand-written rules, so every recommendation can be explained.
- A full build planner or community build platform. Deadlock already has one in-game.
- User accounts or saved builds.

## 5. Tech Stack

### Front end

- **Surface:** Web
- **Tools:** One HTML page (`src/main/resources/static/index.html`) with plain CSS and JavaScript, no framework
- **Why:** I play Deadlock on my PC, so a browser tab I can alt-tab to, or keep on a second monitor, fits where I have the problem. The page only needs a hero grid and a results list, so a framework would add setup without adding anything I need yet.

### Back end

| Piece | Choice | Why |
|---|---|---|
| Server / API | Java 21 + Spring Boot (REST controllers, `JdbcTemplate`) | Java is the language I know best, and Spring Boot gives me a web server, JSON conversion and a database connection with little setup. I write plain SQL through `JdbcTemplate` because the scoring is one SQL query with joins. |
| Data storage | PostgreSQL | The data is naturally relational: heroes have threats, items counter threats, and junction tables link them. SQL joins and `SUM` do the scoring in the database. |
| Outside services | None | All hero, item and threat data is entered by me in `db/seed.sql`. |
| Container | Docker (multi-stage `Dockerfile`) | Packages Java and the app into one image that runs the same on my PC and on the server. The first stage builds the jar with the JDK; the second runs it on a smaller image that only has the JRE. |
| Hosting | Render (free web service) | Builds the `Dockerfile` straight from GitHub and redeploys on every push to `main`. Secrets (database URL, username, password) are environment variables in Render, not in the repo. |
| Hosted database | Neon (free PostgreSQL) | Render's free database is deleted after 30 days; Neon's free tier isn't. It's in the same region as the app (US East, Ohio) to keep queries fast. |

### Architecture

```mermaid
flowchart LR
  U["Me (browser)"] --> FE["Front end: index.html<br/>hero grid + results"]
  subgraph Render["Render: Docker container"]
    API["Back end: Spring Boot<br/>HeroController, RecommendationController"]
  end
  FE -- "GET /api/heroes<br/>GET /api/recommendations?enemies=..." --> API
  API -- "SQL query" --> DB[("Neon: PostgreSQL<br/>heroes, threats, items,<br/>hero_threats, item_threat_relationships,<br/>item_hero_modifiers, item_hero_synergies")]
  DB -- "rows" --> API
  API -- "JSON" --> FE
```

1. When the page loads, it calls `GET /api/heroes` and draws one card per hero.
2. When I pick enemies (and optionally my own hero) and click **Recommend items**, it calls `GET /api/recommendations?enemies=Grey Talon,Mina&myHero=Vindicta`.
3. `RecommendationController` runs the scoring query in PostgreSQL, groups the rows by item, and returns JSON.
4. The page draws one card per item, with its score and reasons.

## How the Scoring Works

The recommendation engine is a rule-based scoring system. Items are not scored against heroes directly. Instead, each enemy hero is described by the **threats** they bring, and each item is scored by how well it **answers** those threats.

### Threats

A threat is a problem an enemy can create:

| Threat | Meaning |
|---|---|
| High Sustain | Self healing, shielding or external healing |
| Weapon Damage / Spirit Damage | Steady weapon or spirit damage |
| Weapon Burst / Spirit Burst | A high burst of weapon or spirit damage |
| High Mobility | Hard to catch or escape from |
| Soft Crowd Control | Slows, silences and other limits that still let you walk |
| Hard Crowd Control | Stuns and displacements |
| Flight | Can fly or hover in the air |
| Lingering Debuffs | Effects that stay on you for a set time and tick or weaken you |
| Stacking Burst | Stacks build up, then pop for burst damage |
| High Health | High effective HP from resists, base HP or HP scaling |

A threat is defined by **what counters it**. For example, Lingering Debuffs and Stacking Burst are separate because Debuff Reducer helps against lingering effects but not against stacks.

Each enemy hero is linked to the threats they bring **with their most common build** (`hero_threats`). For example, Holliday is listed for Spirit Damage, not Weapon Damage, because she is usually built for spirit.

### Effectiveness

Each item is linked to the threats it counters, with an effectiveness score and a reason (`item_threat_relationships`):

| Score | Meaning |
|---|---|
| 1 | Helps a little |
| 2 | Solid answer |
| 3 | Core counter |

Only items that actually address a threat get a row. No row means the item does not help against that threat.

The scores follow a few consistent rules:

- **Passive resists** (Bullet Vest, Metal Skin, Plated Armor, Spirit Resilience) score high against **steady** damage and low against **burst**.
- **Shields** (Weapon Shielding, Spirit Shielding) score high against **burst** and low against **steady** damage.
- **Upgraded items score higher** than the items they are built from.

### Matchup modifiers

Threats are general rules, and some heroes are exceptions. A matchup modifier (`item_hero_modifiers`) adds or removes points for one item against one hero, from −3 to +3, with a reason:

| Item | Hero | Modifier | Why |
|---|---|---|---|
| Plated Armor | Abrams | −2 | Most of Abrams' weapon damage is melee, so plated armor does little against him |
| Knockdown | Vindicta | +3 | Flight is Vindicta's most important ability and has a long cooldown |
| Slowing Hex | Holliday | −1 | It doesn't stop her from using a jump pad that's already placed |

Rule of thumb: if the same interaction applies to several heroes, it's a **threat**. If it applies to one hero's specific ability, it's a **modifier**.

### Calculating a score

For a given enemy team:

1. Find every threat each enemy hero brings.
2. Find every item that counters each of those threats.
3. Add up the effectiveness for each item. If two enemies bring the same threat, the item counts for both, so items that answer several enemies rank higher.
4. Add any matchup modifiers for those enemies.
5. If I picked my own hero, add its hero synergy points (see below).
6. Drop items whose counter points (steps 3 and 4) are 0 or less, then sort by the total score, highest first. Ties go to the cheaper item.

The query lives in [`RecommendationController.java`](src/main/java/com/johan/deadlock_build_advisor/recommendation/RecommendationController.java). A version you can run directly in pgAdmin is in [`db/queries/recommend_items.sql`](db/queries/recommend_items.sql); it doesn't include hero synergy.

### Hero synergy

Picking my own hero adds points to counter items that strong players also buy on that hero (`item_hero_synergies`). The points come from [buildlocker.gg](https://buildlocker.gg)'s "Common Eternus Items" pages: how often the top 2% of ranked players (about 10,000 matches per hero) end a game with that item. Collected on 2026-12-16.

| Points | Bought in |
|---|---|
| +3 | 60% or more of games |
| +2 | 30–59% |
| +1 | 15–29% |
| none | under 15% |

Synergy only reorders counter items. An item that doesn't counter any enemy is never added just because it fits my hero.

Example: enemies **Grey Talon** and **Mina**. Counterspell scores 7 from Spirit Burst and Soft Crowd Control. Playing as **Vindicta** adds +3, because 68% of top Vindicta players buy it, so it rises from third to first with 10.

### Example

Enemy team: **Grey Talon** (Flight, Spirit Burst, Soft Crowd Control) and **Vindicta** (Flight, Weapon Damage).

| Item | Score | Why |
|---|---|---|
| Knockdown | 9 | Flight 3 (Grey Talon) + Flight 3 (Vindicta) + Vindicta modifier 3 |
| Phantom Strike | 6 | Flight 3 (Grey Talon) + Flight 3 (Vindicta) |
| Slowing Hex | 4 | Flight 2 (Grey Talon) + Flight 2 (Vindicta) |

Both enemies fly, so anti-flight items take the top spots, and Knockdown pulls ahead because of the Vindicta modifier.

The score represents how relevant an item is in the given matchup, not one objectively correct purchase.

### Not used in scoring yet

The schema already has a table for this, but the score doesn't use it yet:

- **Upgrade chains** (`item_components`): which items an upgrade is built from.

## Project Structure

```
Dockerfile                    Builds the app into a Docker image (build stage + run stage)
.dockerignore                 Keeps .env, target/ and other local files out of the image
db/
  schema.sql                  Creates the tables
  seed.sql                    Fills them with heroes, items, threats and their relationships
  seed_synergies.sql          Hero synergy rows from top 2% match data (run after seed.sql)
  patches/                    One-off changes for databases seeded before a seed change
  queries/recommend_items.sql The scoring query, for running in pgAdmin
src/main/java/com/johan/deadlock_build_advisor/
  hero/                       GET /api/heroes
  recommendation/             GET /api/recommendations
src/main/resources/
  application.properties      Database connection settings, read from .env
  static/index.html           The front end
```

## Running Locally

Requirements: Java 21 and PostgreSQL.

1. Create a database, then run `db/schema.sql`, `db/seed.sql` and `db/seed_synergies.sql` in it, in that order (e.g. in pgAdmin's Query Tool).
2. Copy `.env.example` to `.env` and fill in your database URL, username and password. `.env` is gitignored, so your password never ends up in the repo.
3. Start the app:
   ```bash
   ./mvnw spring-boot:run
   ```
4. Open http://localhost:8080.

### With Docker

Requirements: Docker, plus the database and `.env` from steps 1 and 2.

```bash
docker build -t deadlock-build-advisor .
docker run --rm -p 8080:8080 --env-file .env -e DB_URL=jdbc:postgresql://host.docker.internal:5432/<your_db> deadlock-build-advisor
```

Inside a container, `localhost` means the container itself, so `host.docker.internal` points it at the database on your PC. `.dockerignore` keeps `.env` out of the image; `--env-file` passes the values in when the container starts.

## Deployment

1. **Neon** hosts the database. I ran `db/schema.sql` and `db/seed.sql` there once, and I rerun them whenever the seed changes.
2. **Render** builds the `Dockerfile` from the `main` branch and redeploys on every push.
3. Render passes `DB_URL`, `DB_USERNAME` and `DB_PASSWORD` to the container as environment variables. It also passes `PORT`, which `application.properties` reads with `server.port=${PORT:8080}`.
