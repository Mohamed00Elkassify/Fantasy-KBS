// =====================================================================
// Fantasy Football Knowledge Graph - load script (AuraDB / any Neo4j)
// =====================================================================

// ---------- BLOCK 0: constraints ----------
CREATE CONSTRAINT club_id IF NOT EXISTS FOR (c:Club) REQUIRE c.id IS UNIQUE;
CREATE CONSTRAINT player_id IF NOT EXISTS FOR (p:Player) REQUIRE p.id IS UNIQUE;
CREATE CONSTRAINT gw_n IF NOT EXISTS FOR (g:Gameweek) REQUIRE g.n IS UNIQUE;
CREATE CONSTRAINT fixture_id IF NOT EXISTS FOR (f:Fixture) REQUIRE f.id IS UNIQUE;
CREATE CONSTRAINT squad_id IF NOT EXISTS FOR (s:Squad) REQUIRE s.id IS UNIQUE;

// ---------- BLOCK 1: clubs ----------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/Mohamed00Elkassify/Fantasy-KBS/refs/heads/main/data/clubs.csv' AS row
MERGE (c:Club {id: toInteger(row.club_id)})
SET c.name = row.name, c.short = row.short_name;

// ---------- BLOCK 2: gameweeks ----------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/Mohamed00Elkassify/Fantasy-KBS/refs/heads/main/data/gameweeks.csv' AS row
MERGE (:Gameweek {n: toInteger(row.gw)});

// ---------- BLOCK 3: players + PLAYS_FOR ----------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/Mohamed00Elkassify/Fantasy-KBS/refs/heads/main/data/players.csv' AS row
MATCH (c:Club {id: toInteger(row.club_id)})
MERGE (p:Player {id: row.player_id})
SET p.name = row.name, p.position = row.position, p.price = toFloat(row.price)
MERGE (p)-[:PLAYS_FOR]->(c);

// ---------- BLOCK 4: fixtures ----------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/Mohamed00Elkassify/Fantasy-KBS/refs/heads/main/data/fixtures.csv' AS row
MATCH (g:Gameweek {n: toInteger(row.gw)})
MATCH (h:Club {id: toInteger(row.home_club_id)})
MATCH (a:Club {id: toInteger(row.away_club_id)})
MERGE (f:Fixture {id: row.fixture_id})
MERGE (f)-[:IN_GAMEWEEK]->(g)
MERGE (h)-[:HOME_IN]->(f)
MERGE (a)-[:AWAY_IN]->(f);

// ---------- BLOCK 5: red cards ----------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/Mohamed00Elkassify/Fantasy-KBS/refs/heads/main/data/cards.csv' AS row
MATCH (p:Player {id: row.player_id})
MATCH (g:Gameweek {n: toInteger(row.gw)})
MERGE (p)-[r:GOT_CARD {id: row.card_id}]->(g)
SET r.type = 'red';

// ---------- BLOCK 6: squads ----------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/Mohamed00Elkassify/Fantasy-KBS/refs/heads/main/data/squads.csv' AS row
MERGE (s:Squad {id: row.squad_id})
SET s.owner = row.owner_name;

// ---------- BLOCK 7: squad players ----------
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/Mohamed00Elkassify/Fantasy-KBS/refs/heads/main/data/squad_players.csv' AS row
MATCH (s:Squad {id: row.squad_id})
MATCH (p:Player {id: row.player_id})
MERGE (s)-[r:INCLUDES {slot: row.slot}]->(p)
SET r.starter = (toLower(row.is_starter) = 'true');

// ---------- BLOCK 8: verification (expected: 8, 270, 6, 24, 7, 4, 60) ----------
MATCH (c:Club) RETURN 'clubs' AS what, count(c) AS n
UNION ALL MATCH (p:Player) RETURN 'players' AS what, count(p) AS n
UNION ALL MATCH (g:Gameweek) RETURN 'gameweeks' AS what, count(g) AS n
UNION ALL MATCH (f:Fixture) RETURN 'fixtures' AS what, count(f) AS n
UNION ALL MATCH ()-[r:GOT_CARD]->() RETURN 'red cards' AS what, count(r) AS n
UNION ALL MATCH (s:Squad) RETURN 'squads' AS what, count(s) AS n
UNION ALL MATCH ()-[r:INCLUDES]->() RETURN 'squad slots' AS what, count(r) AS n;
