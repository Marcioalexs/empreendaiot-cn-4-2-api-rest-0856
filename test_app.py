from app import app


def test_health_aluno_0856():
    with app.test_client() as client:
        response = client.get("/health")

        assert response.status_code == 200

        dados = response.get_json()

        assert dados["status"] == "ok"
        assert dados["aluno_id"] == "aluno-0856"


def test_put_invalido_0856():
    with app.test_client() as client:
        response = client.put(
            "/itens/0856",
            json={}
        )

        assert response.status_code == 400
        assert response.get_json()["aluno_id"] == "aluno-0856"

