FROM node:22-bookworm-slim

ENV NODE_ENV=production
WORKDIR /app

# Prisma needs OpenSSL inside the container
RUN apt-get update \
  && apt-get install -y --no-install-recommends openssl ca-certificates \
  && rm -rf /var/lib/apt/lists/*

COPY package*.json ./
RUN npm ci --include=dev --no-audit --no-fund

COPY . .

RUN npx prisma generate \
  && mkdir -p uploads \
  && chown -R node:node /app

USER node

EXPOSE 3001

# Apply any pending migrations, then start the API
CMD ["sh", "-c", "npx prisma migrate deploy && node server.js"]
