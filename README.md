# jenkins-devsecops-pipeline

Pipeline **DevSecOps** declarativo para Jenkins que integra construcción, pruebas E2E y
**tres capas de seguridad** —SCA, escaneo de contenedor y DAST— con un **Security Gate**
que detiene el pipeline si se superan los umbrales de vulnerabilidades definidos.

> Los tests E2E que valida este pipeline provienen de
> [cypress-e2e-suite](https://github.com/arlex13/cypress-e2e-suite).

## Stack

![Jenkins](https://img.shields.io/badge/Jenkins-D24939?style=flat&logo=jenkins&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white)
![Trivy](https://img.shields.io/badge/Trivy-1904DA?style=flat&logo=aqua&logoColor=white)
![OWASP](https://img.shields.io/badge/OWASP_ZAP-000000?style=flat&logo=owasp&logoColor=white)

## Diagrama del pipeline

```mermaid
flowchart LR
    A[1. Checkout] --> B[2. Build & Install]
    B --> C[3. SCA<br/>npm audit]
    C --> D[4. E2E Tests<br/>Cypress]
    D --> E[5. Container Scan<br/>Trivy]
    E --> F[6. DAST<br/>OWASP ZAP]
    F --> G{7. Security Gate}
    G -->|Pasa umbrales| H[✅ Deploy / Success]
    G -->|Excede umbrales| I[❌ Fail Build]
```

Versión en texto (respaldo):

```
Checkout → Build → SCA → E2E Tests → Trivy → ZAP → [SECURITY GATE] → ✅/❌
```

## Etapas del pipeline

| # | Etapa | Qué hace | Herramienta |
|---|---|---|---|
| 1 | Checkout | Clona el código de la suite de tests | git |
| 2 | Build & Install | Instala dependencias | npm |
| 3 | SCA | Escanea vulnerabilidades en dependencias | npm audit |
| 4 | E2E Tests | Ejecuta pruebas funcionales | Cypress |
| 5 | Container Scan | Escanea la imagen Docker | Trivy |
| 6 | DAST | Escaneo dinámico de la app en ejecución | OWASP ZAP |
| 7 | Security Gate | Aprueba o detiene según umbrales | script propio |

## Security Gate

El gate (`scripts/security-gate.sh`) suma las vulnerabilidades de los reportes de SCA y
Trivy y las compara con los umbrales:

| Severidad | Umbral permitido | Acción si se supera |
|---|---|---|
| CRITICAL | 0 | Falla el build |
| HIGH | 5 | Falla el build |

## Cómo levantar Jenkins localmente

```bash
# 1. Levantar Jenkins con Docker
docker compose up -d

# 2. Obtener la contraseña inicial
docker exec jenkins-devsecops cat /var/jenkins_home/secrets/initialAdminPassword

# 3. Abrir http://localhost:8080 y completar el setup

# 4. Crear un Pipeline job que apunte a este repositorio (usa el Jenkinsfile)
```

## Demo

![Pipeline en Jenkins](docs/jenkins-pipeline.png)

## Licencia

MIT © 2026 Wilson Alexander Caal Pacay
