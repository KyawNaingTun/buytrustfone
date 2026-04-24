FROM oven/bun:1-alpine AS base
WORKDIR /app

COPY api_app/package.json api_app/bun.lock ./
RUN bun install --frozen-lockfile --production

COPY api_app/tsconfig.json ./
COPY api_app/src ./src

ENV NODE_ENV=production

CMD ["bun", "run", "start"]
