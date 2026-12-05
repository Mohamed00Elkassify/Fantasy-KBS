# Fantasy Football Knowledge-Based System (Neo4j + Python + Streamlit)

A knowledge-based system built on a Neo4j knowledge graph. It checks fantasy-football squads
and applies inference rules (e.g. red card -> suspended -> needs substitution -> bench replacement),
always returning a decision with the reasons behind it.

## Project structure
| Path | Purpose |
|---|---|
| `data/` | The 7 source CSV files (clubs, players, gameweeks, fixtures, cards, squads, squad_players) |
| `cypher/` | Cypher scripts: graph loading, then inference rules |
| `engine/` | Python: Neo4j connection, rules, inference engine, explanations |
| `tests/` | pytest tests on the demo squads |
| `app.py` | Streamlit user interface (to be added) |


## Phases
1. Knowledge Graph: load the CSVs into Neo4j (`cypher/01_load_graph.cypher`)
2. Inference Engine: rules + explanations
3. Python Integration: connection, validation, error handling
4. User Interface: Streamlit

## Setup
1. `pip install -r requirements.txt`
2. Copy `.env.example` to `.env` and fill in your Neo4j credentials
3. Load the graph with `cypher/01_load_graph.cypher` 
4. Test the connection: `python -m engine.db`
5. Run the app (once added): `streamlit run app.py`
