#!/usr/bin/env bash
# Security Gate: evalúa los reportes de los escaneos contra umbrales definidos.
# Falla el pipeline (exit 1) si se superan los límites de vulnerabilidades.
set -euo pipefail

MAX_CRITICAL="${MAX_CRITICAL_VULNS:-0}"
MAX_HIGH="${MAX_HIGH_VULNS:-5}"

echo "=============================================="
echo " SECURITY GATE"
echo " Umbral CRITICAL permitido: ${MAX_CRITICAL}"
echo " Umbral HIGH permitido:     ${MAX_HIGH}"
echo "=============================================="

CRITICAL_COUNT=0
HIGH_COUNT=0

# --- Evaluar reporte SCA (npm audit) ---
if [[ -f security/sca-report.json ]]; then
  C=$(grep -o '"critical":[0-9]*' security/sca-report.json | head -1 | grep -o '[0-9]*' || echo 0)
  H=$(grep -o '"high":[0-9]*' security/sca-report.json | head -1 | grep -o '[0-9]*' || echo 0)
  CRITICAL_COUNT=$((CRITICAL_COUNT + ${C:-0}))
  HIGH_COUNT=$((HIGH_COUNT + ${H:-0}))
  echo "SCA  → critical: ${C:-0}, high: ${H:-0}"
fi

# --- Evaluar reporte Trivy ---
if [[ -f security/trivy-report.json ]]; then
  TC=$(grep -o '"Severity":"CRITICAL"' security/trivy-report.json | wc -l || echo 0)
  TH=$(grep -o '"Severity":"HIGH"' security/trivy-report.json | wc -l || echo 0)
  CRITICAL_COUNT=$((CRITICAL_COUNT + TC))
  HIGH_COUNT=$((HIGH_COUNT + TH))
  echo "Trivy → critical: ${TC}, high: ${TH}"
fi

echo "----------------------------------------------"
echo "TOTAL → critical: ${CRITICAL_COUNT}, high: ${HIGH_COUNT}"
echo "----------------------------------------------"

# --- Decisión del gate ---
if (( CRITICAL_COUNT > MAX_CRITICAL )); then
  echo "❌ GATE FALLIDO: ${CRITICAL_COUNT} vulnerabilidades CRITICAL exceden el umbral (${MAX_CRITICAL})."
  exit 1
fi

if (( HIGH_COUNT > MAX_HIGH )); then
  echo "❌ GATE FALLIDO: ${HIGH_COUNT} vulnerabilidades HIGH exceden el umbral (${MAX_HIGH})."
  exit 1
fi

echo "✅ GATE APROBADO: las vulnerabilidades están dentro de los umbrales."
exit 0
