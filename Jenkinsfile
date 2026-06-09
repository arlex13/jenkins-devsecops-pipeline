// Pipeline DevSecOps declarativo.
// Integra build, tests, y tres capas de seguridad (SCA, contenedor, DAST)
// con un Security Gate que detiene el pipeline si se superan los umbrales.
pipeline {
    agent any

    environment {
        APP_NAME   = 'cypress-e2e-suite'
        IMAGE_TAG  = "${APP_NAME}:${BUILD_NUMBER}"
        // Umbrales del Security Gate
        MAX_CRITICAL_VULNS = '0'
        MAX_HIGH_VULNS     = '5'
    }

    options {
        timeout(time: 30, unit: 'MINUTES')
        timestamps()
    }

    stages {

        stage('1. Checkout') {
            steps {
                echo 'Clonando código fuente...'
                // Los tests E2E provienen del repo cypress-e2e-suite
                git branch: 'main',
                    url: 'https://github.com/arlex13/cypress-e2e-suite.git'
            }
        }

        stage('2. Build & Install') {
            steps {
                echo 'Instalando dependencias...'
                sh 'npm ci || npm install'
            }
        }

        stage('3. SCA - Dependency Scan') {
            steps {
                echo 'Escaneo de composición de software (dependencias)...'
                // npm audit como SCA básico; exporta el resultado a JSON
                sh 'npm audit --audit-level=high --json > security/sca-report.json || true'
                sh 'cat security/sca-report.json | head -50'
            }
        }

        stage('4. E2E Tests') {
            steps {
                echo 'Ejecutando tests E2E de Cypress...'
                sh 'npx cypress run --spec "cypress/e2e/auth/**,cypress/e2e/cart/**" || true'
            }
        }

        stage('5. Container Scan - Trivy') {
            steps {
                echo 'Construyendo imagen y escaneando con Trivy...'
                sh '''
                    docker build -t ${IMAGE_TAG} . || echo "Build de imagen omitido"
                    trivy image --severity CRITICAL,HIGH \
                        --format json --output security/trivy-report.json \
                        ${IMAGE_TAG} || true
                '''
            }
        }

        stage('6. DAST - OWASP ZAP') {
            steps {
                echo 'Escaneo dinámico (DAST) con OWASP ZAP baseline...'
                sh '''
                    docker run --rm -v $(pwd)/security:/zap/wrk/:rw \
                        ghcr.io/zaproxy/zaproxy:stable \
                        zap-baseline.py -t https://www.saucedemo.com \
                        -J zap-report.json || true
                '''
            }
        }

        stage('7. Security Gate') {
            steps {
                echo 'Evaluando Security Gate...'
                script {
                    // Lógica del gate: lee los reportes y decide si pasa o falla.
                    sh 'bash scripts/security-gate.sh'
                }
            }
        }
    }

    post {
        always {
            echo 'Archivando reportes de seguridad...'
            archiveArtifacts artifacts: 'security/*.json', allowEmptyArchive: true
        }
        success {
            echo '✅ Pipeline completado: el build pasó el Security Gate.'
        }
        failure {
            echo '❌ Pipeline detenido: revisar reportes de seguridad.'
        }
    }
}
