#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 || $# -gt 3 ]]; then
    printf 'Uso: bash scripts/executar.sh {compras|fraude} BANCO [CSV_NO_SERVIDOR]\n' >&2
    exit 2
fi

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
case "$1" in
    compras)
        project_sql="$project_root/trabalho2/script.sql"
        project_csv="${3:-$project_root/trabalho2/customer_shopping_data.csv}"
        ;;
    fraude)
        project_sql="$project_root/outros_trab/trabalhofinal/script.sql"
        project_csv="${3:-$project_root/outros_trab/trabalhofinal/bank_fraud_sample.csv}"
        ;;
    *)
        printf 'Projeto desconhecido: %s. Use compras ou fraude.\n' "$1" >&2
        exit 2
        ;;
esac

psql -X -v ON_ERROR_STOP=1 -v csv_path="$project_csv" -d "$2" \
    -f "$project_root/scripts/configurar_csv.sql" -f "$project_sql"

