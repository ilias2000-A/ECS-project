
import pytest
from app.app import app


@pytest.fixture
def client():
    app.config["TESTING"] = True

    with app.test_client() as client:
        yield client


def test_homepage_returns_200(client):
    response = client.get("/")

    assert response.status_code == 200


def test_homepage_returns_expected_message(client):
    response = client.get("/")

    assert response.get_json() == {
        "message": "Hello from my ECS DevOps project!"
    }


def test_health_endpoint_returns_200(client):
    response = client.get("/health")

    assert response.status_code == 200


def test_health_endpoint_returns_ok(client):
    response = client.get("/health")

    assert response.get_json() == {"status": "ok"}
