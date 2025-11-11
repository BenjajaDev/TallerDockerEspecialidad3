# etapa de build
FROM node:18-alpine AS builder
WORKDIR /app

# copiar package.json primero para aprovechar cache
COPY package*.json ./

# instalar dependencias
RUN npm install

# copiar el resto del código
COPY . .

# etapa final
FROM node:18-alpine AS runner
WORKDIR /app

# crear usuario no-root por seguridad
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# copiar desde builder solo lo necesario
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/src ./src
COPY --from=builder /app/package.json ./package.json

# cambiar a usuario sin privilegios
USER appuser

# puerto de la api
EXPOSE 3000

# iniciar la aplicación
CMD [ "node", "src/index.js" ]