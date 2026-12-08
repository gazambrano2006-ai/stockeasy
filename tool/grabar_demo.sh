#!/bin/sh
# Graba el video de respaldo de la demo (plan B de la defensa).
# Requisitos: compilación en build/web, Node con e2e/node_modules y ffmpeg.
# Uso desde la raíz: sh tool/grabar_demo.sh [salida.mp4]
set -eu
salida=${1:-evidencias/video/demo_stockeasy.mp4}
mkdir -p "$(dirname "$salida")"
(cd e2e && DEMO=1 E2E_CANAL=${E2E_CANAL:-chrome} npx playwright test tests/demo.spec.mjs --retries=0 --reporter=line)
ffmpeg -loglevel error -y -f concat -safe 0 -i e2e/demo-cuadros/cuadros.ffconcat \
    -vf "scale=1280:-2,fps=30,format=yuv420p" -c:v libx264 -preset slow -crf 26 \
    -movflags +faststart "$salida"
echo "Video guardado en $salida"
