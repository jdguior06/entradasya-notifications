# =====================================================================
# Imagen Docker de EntradasYa · notifications  (correos por SMTP, interno)
#
#   docker build -t entradasya-notifications .
#   docker run --rm -p 3006:3006 --env-file docker.env entradasya-notifications
#
# Dos etapas: "build" compila con todas las dependencias; la imagen final solo
# lleva lo necesario para ejecutar y corre con un usuario sin privilegios.
# Instrucciones completas en DOCKER.md.
# =====================================================================


# ---------------------------------------------------------------- 1) build
FROM node:22-bookworm-slim AS build
WORKDIR /app

# Primero solo los manifiestos: si no cambian, Docker reutiliza la capa de "npm ci" (build más rápido).
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .
RUN npm run build

# ---------------------------------------------------------------- 2) imagen final
FROM node:22-bookworm-slim AS runtime
RUN npm install -g npm@12.2.3 && npm cache clean --force
ENV NODE_ENV=production \
    SERVICE_NAME=notifications \
    PORT=3006
WORKDIR /app

COPY --from=build --chown=node:node /app/package.json /app/package-lock.json ./
COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/dist ./dist

USER node
EXPOSE 3006

# Docker marca el contenedor como "healthy" cuando GET /health responde 200.
HEALTHCHECK --interval=15s --timeout=3s --start-period=20s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:'+process.env.PORT+'/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

CMD ["node", "dist/main.js"]
