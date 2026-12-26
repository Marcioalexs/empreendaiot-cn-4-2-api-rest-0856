"""API REST didática — EmpreendAIoT | matrícula parcial 0856.

O dicionário ITENS armazena recursos apenas durante a vida do processo.
Não há sessão de cliente em RAM. Em produção, use banco compartilhado.
"""
from flask import Flask, jsonify, request

app = Flask(__name__)
ITENS = {}
ALUNO_ID = "aluno-0856"


@app.after_request
def identificar_resposta(response):
    response.headers["X-Aluno-ID"] = "0856"
    return response


@app.get("/health")
def health():
    return jsonify({"status": "ok", "aluno_id": ALUNO_ID, "servico": "api-rest-0856"}), 200


@app.put("/itens/<item_id>")
def upsert_item(item_id):
    dados = request.get_json(silent=True)
    if not isinstance(dados, dict) or not isinstance(dados.get("nome"), str) or not dados["nome"].strip():
        return jsonify({"erro": "campo 'nome' obrigatorio", "aluno_id": ALUNO_ID}), 400

    ITENS[item_id] = {"id": item_id, "nome": dados["nome"].strip(), "aluno_id": ALUNO_ID}
    return jsonify(ITENS[item_id]), 200


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=8080, debug=False)
