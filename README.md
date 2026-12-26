# EmpreendAIoT — API REST no Cloud Shell — 0856

Atividade de fixação de Computação em Nuvem, **Lab 1**.

## Conteúdo
- `app.py`: API Flask, sem sessões por usuário em RAM, identificada por `0856`.
- `.gitignore`: impede o versionamento de credenciais e ambientes locais.
- `requirements.txt`: dependência Flask.
- `setup_cloud_shell_0856.sh`: cria o ambiente, executa a aplicação e gera as evidências reais.
- `logs/`: gerado localmente ao executar o laboratório; não é enviado ao GitHub.

## Execução no Google Cloud Shell

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python3 app.py
```

Em outro terminal do Cloud Shell:

```bash
curl -v http://127.0.0.1:8080/health
curl -v -X PUT http://127.0.0.1:8080/itens/0856 -H 'Content-Type: application/json' -d '{}'
```

Resultado esperado: 200 no health e 400 no PUT inválido. Os valores efetivamente recebidos constarão apenas nos logs gerados por **sua própria execução**.

## Evidência (saída bruta, com cabeçalhos e status)

```bash
bash setup_cloud_shell_0856.sh
```

O script produz `logs/curl-health-0856.txt`, `logs/curl-put-invalido-0856.txt` e `logs/evidencias-curl-0856.txt`. Anexe o arquivo combinado no Moodle. A pasta `logs/` está no `.gitignore` para evitar publicar informações do terminal sem conferência.

## Observação arquitetural

A API é stateless em relação à **sessão do cliente**: cada chamada contém o que precisa para ser atendida, sem depender de uma sessão anterior em RAM. O dicionário `ITENS` é armazenamento temporário de **recursos** (não é banco persistente); reiniciar a API perde os itens. Em produção, deve ser substituído por armazenamento compartilhado e durável.

## Segurança
Não inserir tokens, senhas, `.env`, chave SSH, dados pessoais ou matrícula completa no código ou nos logs. A identificação acadêmica se limita a `0856`.
