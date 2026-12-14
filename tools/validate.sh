#!/usr/bin/env bash
# Valida o projeto: importa, roda os testes e abre a cena principal sem janela por ~3 segundos.
# Uso: ./tools/validate.sh   (ou GODOT=/caminho/do/godot ./tools/validate.sh)
set -u
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
falhou=0

echo "== Importando o projeto =="
"$GODOT" --headless --path . --import >/tmp/ga_import.log 2>&1 || true
if grep -E "SCRIPT ERROR|Parse Error|ERROR:" /tmp/ga_import.log; then falhou=1; fi

echo "== Rodando testes =="
"$GODOT" --headless --path . --script res://tests/run_tests.gd 2>&1 | tee /tmp/ga_tests.log
if [ "${PIPESTATUS[0]}" -ne 0 ] || grep -qE "SCRIPT ERROR|Parse Error" /tmp/ga_tests.log; then falhou=1; fi

echo "== Abrindo a cena principal (smoke test) =="
"$GODOT" --headless --path . --quit-after 180 >/tmp/ga_smoke.log 2>&1 || true
if grep -E "SCRIPT ERROR|Parse Error|ERROR:" /tmp/ga_smoke.log; then falhou=1; fi

if [ "$falhou" -ne 0 ]; then
  echo "VALIDAÇÃO FALHOU"
  exit 1
fi
echo "VALIDAÇÃO OK"
