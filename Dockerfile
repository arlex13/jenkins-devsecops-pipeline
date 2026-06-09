# Imagen mínima para empaquetar la suite de tests (objeto del escaneo de Trivy).
FROM cypress/included:13.13.0

WORKDIR /app
COPY package*.json ./
RUN npm ci || npm install
COPY . .

CMD ["npx", "cypress", "run"]
