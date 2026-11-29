#!/usr/bin/env bash
# Demonstração API ENADE para gravação. Requer laboratório já iniciado e fixtures no Elasticsearch.
set -euo pipefail
cd "$(dirname "$0")/.."
API="${API_URL:-http://localhost:8000}"
if [ ! -f .env.evaluation ]; then
  echo "ERRO: .env.evaluation ausente. Prepare o laboratório antes."
  exit 1
fi
# Lê somente as duas variáveis necessárias, sem imprimir o arquivo.
STUDENT_PASS="$(grep '^EVAL_STUDENT_PASSWORD=' .env.evaluation | cut -d= -f2-)"
TEACHER_PASS="$(grep '^EVAL_TEACHER_PASSWORD=' .env.evaluation | cut -d= -f2-)"
if [ -z "$STUDENT_PASS" ] || [ -z "$TEACHER_PASS" ]; then
  echo "ERRO: senhas de laboratório ausentes."
  exit 1
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
request() { curl -sS "$@"; }
echo "== 1. Health =="
request "$API/health" | tee "$TMP/health.json"
echo
echo "== 2. Login estudante =="
request -X POST "$API/auth/login" -H 'Content-Type: application/json' \
  -d "$(python3 -c 'import json,sys; print(json.dumps({"username":"estudante","password":sys.argv[1]}))' "$STUDENT_PASS")" > "$TMP/student_login.json"
STUDENT_TOKEN="$(python3 -c 'import json; print(json.load(open(sys.argv[1]))["access_token"])' "$TMP/student_login.json")"
request "$API/auth/me" -H "Authorization: Bearer $STUDENT_TOKEN" | tee "$TMP/student_me.json"
echo
echo "== 3. Busca e highlight como estudante (sem gabarito) =="
request "$API/questions?q=sustentabilidade&size=5" -H "Authorization: Bearer $STUDENT_TOKEN" > "$TMP/student_search.json"
python3 - "$TMP/student_search.json" <<'PY'
import json,sys
d=json.load(open(sys.argv[1]))
print("total:",d.get("total"),"itens retornados:",len(d.get("items",[])))
print("IDs:",[x["id"] for x in d.get("items",[])])
print("Gabarito exposto:",any("answer_key" in x.get("question",{}) for x in d.get("items",[])))
print("Highlight:",any(x.get("highlight",{}).get("statement") for x in d.get("items",[])))
PY
echo
echo "== 4. Acesso negado estudante a analytics (esperado HTTP 403) =="
STATUS="$(curl -sS -o "$TMP/student_403.json" -w '%{http_code}' "$API/analytics/courses" -H "Authorization: Bearer $STUDENT_TOKEN")"
echo "HTTP $STATUS"
test "$STATUS" = "403"
echo
echo "== 5. Login professor =="
request -X POST "$API/auth/login" -H 'Content-Type: application/json' \
  -d "$(python3 -c 'import json,sys; print(json.dumps({"username":"professor","password":sys.argv[1]}))' "$TEACHER_PASS")" > "$TMP/teacher_login.json"
TEACHER_TOKEN="$(python3 -c 'import json; print(json.load(open(sys.argv[1]))["access_token"])' "$TMP/teacher_login.json")"
request "$API/auth/me" -H "Authorization: Bearer $TEACHER_TOKEN" | tee "$TMP/teacher_me.json"
echo
echo "== 6. Analytics como professor (esperado HTTP 200) =="
STATUS="$(curl -sS -o "$TMP/analytics.json" -w '%{http_code}' "$API/analytics/courses" -H "Authorization: Bearer $TEACHER_TOKEN")"
echo "HTTP $STATUS"; test "$STATUS" = "200"
python3 - "$TMP/analytics.json" <<'PY'
import json,sys
d=json.load(open(sys.argv[1]))
print("Cursos/áreas agregados:",d)
PY
echo
echo "== 7. Professor busca e seleciona questão no carrinho =="
request "$API/questions?q=sustentabilidade&size=1" -H "Authorization: Bearer $TEACHER_TOKEN" > "$TMP/teacher_search.json"
QUESTION_ID="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["items"][0]["id"] if d.get("items") else "")' "$TMP/teacher_search.json")"
test -n "$QUESTION_ID"
SESSION="video-demo"
request -X POST "$API/cart/$SESSION" -H "Authorization: Bearer $TEACHER_TOKEN" \
  -H 'Content-Type: application/json' -d "$(python3 -c 'import json,sys; print(json.dumps({"question_id":sys.argv[1]}))' "$QUESTION_ID")" | tee "$TMP/cart.json"
echo
echo "== 8. Exportação JSON (esperado HTTP 200) =="
STATUS="$(curl -sS -o "$TMP/export.json" -w '%{http_code}' "$API/cart/$SESSION/export.json" -H "Authorization: Bearer $TEACHER_TOKEN")"
echo "HTTP $STATUS"; test "$STATUS" = "200"
echo
echo "== 9. Exportação PDF (esperado HTTP 200) =="
STATUS="$(curl -sS -o "$TMP/export.pdf" -w '%{http_code}' "$API/cart/$SESSION/export.pdf" -H "Authorization: Bearer $TEACHER_TOKEN")"
echo "HTTP $STATUS"; test "$STATUS" = "200"
file "$TMP/export.pdf" || true
echo
echo "DEMO CONCLUÍDA. Nenhum token ou senha foi impresso."
