#!/usr/bin/env bash
set -euo pipefail

fail() {
  printf 'Falha de segurança Git: %s\n' "$1" >&2
  exit 1
}

root="$(git rev-parse --show-toplevel)"
cd "$root"

for required in .gitignore .env.example; do
  [[ -f "$required" ]] || fail "arquivo obrigatório ausente: $required"
done

git ls-files --error-unmatch .env.example >/dev/null 2>&1 || fail ".env.example precisa estar versionado"
for local_env in .env .env.local .env.production; do
  git check-ignore -q -- "$local_env" || fail "$local_env não está ignorado pelo Git"
done
git check-ignore -q -- .env.example && fail ".env.example não deve ser ignorado"

while IFS= read -r -d '' path; do
  name="${path##*/}"
  if [[ "$name" == ".env" || ( "$name" == .env.* && "$path" != ".env.example" ) ]]; then
    fail "arquivo de ambiente versionado: $path"
  fi
  case "${name,,}" in
    *.keytab|*.pem|*.key|*.p12|*.pfx|*.jks) fail "arquivo de chave/certificado versionado: $path" ;;
  esac
done < <(git ls-files -z)

python3 - <<'PY'
from pathlib import Path

required = {"API_SECRET", "REDIS_PASSWORD", "LDAP_PASSWORD", "KRB5_KDC_MASTER_PASSWORD"}
values = {}
for raw in Path(".env.example").read_text().splitlines():
    line = raw.strip()
    if not line or line.startswith("#") or "=" not in line:
        continue
    key, value = line.split("=", 1)
    values[key.strip()] = value.strip().strip('"').strip("'")
missing = required - values.keys()
if missing:
    raise SystemExit(".env.example sem chaves obrigatórias: " + ", ".join(sorted(missing)))
for key in sorted(required):
    if not values[key].startswith("CHANGE_ME_"):
        raise SystemExit(f".env.example deve usar marcador CHANGE_ME_ em {key}")
PY

printf 'OK: .env ignorado, .env.example versionado apenas com marcadores e sem arquivos de chave/certificado no Git.\n'
