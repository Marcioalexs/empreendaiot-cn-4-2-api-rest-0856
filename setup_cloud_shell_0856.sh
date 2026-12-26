#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
mkdir -p logs

if [[ ! -d venv ]]; then
  python3 -m venv venv
fi
source venv/bin/activate
python -m pip install -r requirements.txt

# Usa apenas localhost; sem publicação pública da API.
python3 app.py > logs/servidor-0856.log 2>&1 &
SERVER_PID=$!
trap 'kill "$SERVER_PID" 2>/dev/null || true' EXIT

ready=0
for i in $(seq 1 40); do
  if curl --silent --fail http://127.0.0.1:8080/health > /dev/null; then
    ready=1
    break
  fi
  sleep 0.25
done
if [[ "$ready" != 1 ]]; then
  echo 'Falha: API não ficou pronta em http://127.0.0.1:8080' >&2
  cat logs/servidor-0856.log >&2
  exit 1
fi

# A saída de curl -v vai para stderr; 2>&1 garante que nada seja resumido.
# -q evita configurações ocultas em ~/.curlrc que podem acrescentar headers.
# --noproxy evita proxy em 127.0.0.1.
{
  echo '$ curl -q -v --noproxy "*" http://127.0.0.1:8080/health'
  curl -q -v --noproxy '*' http://127.0.0.1:8080/health 2>&1
} > logs/curl-health-0856.txt
{
  echo '$ curl -q -v --noproxy "*" -X PUT http://127.0.0.1:8080/itens/0856 -H "Content-Type: application/json" -d "{}"'
  curl -q -v --noproxy '*' -X PUT http://127.0.0.1:8080/itens/0856 -H 'Content-Type: application/json' -d '{}' 2>&1
} > logs/curl-put-invalido-0856.txt
cat logs/curl-health-0856.txt logs/curl-put-invalido-0856.txt > logs/evidencias-curl-0856.txt

if ! grep -q 'HTTP/1.[01] 200' logs/curl-health-0856.txt; then
  echo 'Erro: teste health não retornou HTTP 200' >&2; exit 1
fi
if ! grep -q 'HTTP/1.[01] 400' logs/curl-put-invalido-0856.txt; then
  echo 'Erro: PUT inválido não retornou HTTP 400' >&2; exit 1
fi
if ! grep -q 'X-Aluno-ID: 0856' logs/evidencias-curl-0856.txt; then
  echo 'Erro: identificação acadêmica 0856 ausente nos cabeçalhos' >&2; exit 1
fi
printf '\nAPROVADO: /health=200 e PUT inválido=400.\n'
printf 'Evidência para Moodle: %s/logs/evidencias-curl-0856.txt\n' "$PWD"
printf '\nConfira o texto do arquivo antes de anexar, principalmente headers e dados sensíveis.\n'
