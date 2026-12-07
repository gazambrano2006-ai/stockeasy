#!/bin/sh
# Ejecutar desde la raíz de StockEasy. Solo se envían datos a un destino temporal.
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

fallar() {
    echo "ERROR: $*" >&2
    exit 1
}

# Todos los commits y pushes se hacen dentro de este subshell aislado.
(
    unset $(git rev-parse --local-env-vars)
    export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_ALLOW_PROTOCOL=file
    git init -q -b trabajo "$tmp/origen"
    git init -q --bare "$tmp/destino.git"
    cp -R .githooks .gitignore .env.example "$tmp/origen/"
    cd "$tmp/origen"
    git config user.name "Prueba StockEasy"
    git config user.email "prueba@example.invalid"
    git config core.hooksPath .githooks
    git remote add destino ../destino.git

    git add .env.example
    git commit -q -m "Plantilla sin credenciales"
    echo "OK 1. Permite guardar .env.example."
    inicial=$(git rev-parse HEAD)
    mkdir 'datos locales'

    probar_archivo() {
        printf '%s\n' 'MODO=prueba' > "$1"
        git add -f -- "$1"
        if git commit -qm "Prueba aislada" >registro 2>&1; then
            fallar "Se aceptó $1"
        fi
        grep -Fq 'StockEasy: archivo de entorno bloqueado' registro || fallar "Rechazo inesperado de $1"
        test "$(git rev-parse HEAD)" = "$inicial" || fallar "El commit cambió"
        git rm -q --cached -- "$1"
        echo "OK $2. Bloquea $1 incluso con git add -f."
    }
    probar_archivo .env 2
    probar_archivo 'datos locales/.env.local' 3
    probar_archivo 'datos locales/.ENV.production' 4

    git push -q destino HEAD:refs/heads/feat/prueba
    test "$(git --git-dir=../destino.git rev-parse refs/heads/feat/prueba)" = "$inicial"
    echo "OK 5. Permite enviar a feat/prueba."

    probar_main() {
        if git push -q destino "$@" >registro 2>&1; then
            fallar "Se aceptó un envío a main"
        fi
        grep -Fq 'StockEasy: envío a main bloqueado' registro || fallar "Error ajeno al hook"
        ramas=$(git --git-dir=../destino.git for-each-ref --format='%(refname)' refs/heads)
        test "$ramas" = refs/heads/feat/prueba || fallar "Cambió el destino"
    }
    probar_main HEAD:refs/heads/main
    echo "OK 6. Bloquea el envío desde trabajo a main."
    probar_main HEAD:refs/heads/otra HEAD:refs/heads/main
    echo "OK 7. Bloquea todo el envío si una de las ramas es main."
)
echo "7 de 7 pruebas superadas."

# La instalación es opcional y se limita a esta copia del repositorio.
if [ "${1:-}" = "--activar" ]; then
    if actual=$(git config --get core.hooksPath); then
        test "$actual" = .githooks || fallar "Ya existe otra ruta de hooks. Se conservó su configuración."
    else
        carpeta=$(git rev-parse --git-path hooks)
        for archivo in "$carpeta"/*; do
            case "$archivo" in *.sample) continue ;; esac
            if [ -f "$archivo" ]; then
                fallar "Hay hooks locales en $carpeta. Se conservó su configuración."
            fi
        done
        git config --local core.hooksPath .githooks
    fi
    echo "Hooks activos en StockEasy."
fi
