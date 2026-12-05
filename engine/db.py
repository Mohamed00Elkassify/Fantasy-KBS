"""Neo4j connection helper (starter). Reads credentials from .env, never from code."""
import os
from dotenv import load_dotenv
from neo4j import GraphDatabase
from neo4j.exceptions import AuthError, ServiceUnavailable

load_dotenv()


def get_driver():
    uri = os.getenv("NEO4J_URI")
    user = os.getenv("NEO4J_USER", "neo4j")
    password = os.getenv("NEO4J_PASSWORD")
    if not uri or not password:
        raise RuntimeError("Missing NEO4J_URI / NEO4J_PASSWORD. Copy .env.example to .env and fill it in.")
    try:
        driver = GraphDatabase.driver(uri, auth=(user, password))
        driver.verify_connectivity()
        return driver
    except AuthError:
        raise RuntimeError("Neo4j authentication failed: check username/password.")
    except ServiceUnavailable:
        raise RuntimeError("Cannot reach Neo4j: check the URI, your internet, or that the database is Running.")


def run_query(query, **params):
    driver = get_driver()
    try:
        with driver.session() as session:
            return [r.data() for r in session.run(query, **params)]
    finally:
        driver.close()


if __name__ == "__main__":
    print(run_query("MATCH (c:Club) RETURN count(c) AS clubs"))
