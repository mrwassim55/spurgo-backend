# Stage 1: Build
FROM node:20-alpine AS builder

# Install build dependencies for native modules (like sqlite3)
RUN apk add --no-cache python3 make g++

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN rm -rf dist *.tsbuildinfo && npm run build

# Prune devDependencies to reduce image size
RUN npm prune --production

# Stage 2: Production
FROM node:20-alpine AS runner

RUN apk add --no-cache libstdc++

WORKDIR /app

COPY --from=builder /app/package*.json ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/landing-dist ./landing-dist
COPY --from=builder /app/admin-dist ./admin-dist
COPY --from=builder /app/web-dist ./web-dist
COPY --from=builder /app/uploads ./uploads

RUN mkdir -p /app/data /app/uploads
VOLUME ["/app/data", "/app/uploads"]

ENV PORT=3000
ENV NODE_ENV=production
ENV DATABASE_PATH=/app/data/spurgo.db
EXPOSE 3000

CMD ["sh", "-c", "if [ -f dist/src/main.js ]; then node dist/src/main.js; elif [ -f dist/main.js ]; then node dist/main.js; else echo 'Fatal: main.js not found in dist!' && ls -la dist && exit 1; fi"]
