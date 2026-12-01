# ─── Frontend Dockerfile (Google Cloud Run) ──────────────────────────────────
# Stage 1: Build TanStack Start / Nitro SSR app
FROM node:22-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# Baked into the client bundle at build time if passed via --build-arg;
# otherwise Vite reads .env.production.
ARG VITE_API_BASE_URL

RUN npm run build

# Stage 2: Run the standalone Nitro Node.js server
FROM node:22-alpine AS runner
WORKDIR /app

ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=8080

COPY --from=builder /app/.output ./.output

EXPOSE 8080

CMD ["node", ".output/server/index.mjs"]
