# ============================================================================
# BaruaDigital frontend — multi-stage Dockerfile
#
# Stages:
#   dev        - Vite dev server with HMR (used by docker-compose for local dev)
#   build       - produces the static production bundle (dist/)
#   production - nginx serving the static bundle (for self-hosted deployments;
#                 Vercel builds directly from the repo and does not use this stage)
# ============================================================================

FROM node:20-alpine AS dev

WORKDIR /app

COPY package.json package-lock.json* ./
RUN npm install

COPY . .

EXPOSE 5173

CMD ["npm", "run", "dev", "--", "--host"]

# ----------------------------------------------------------------------------
FROM node:20-alpine AS build

WORKDIR /app

COPY package.json package-lock.json* ./
RUN npm install

COPY . .
RUN npm run build

# ----------------------------------------------------------------------------
FROM nginx:1.27-alpine AS production

COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
