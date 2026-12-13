FROM node:24-alpine AS build

WORKDIR /app

COPY . .

RUN npm install && \
    npm i -D @sveltejs/adapter-node@6

RUN sed -i -E \
      -e "s|import adapter from '@sveltejs/adapter-[a-z]+';|import adapter from '@sveltejs/adapter-node';|" \
      -e "s|adapter\(\{[^}]*\}\)|adapter()|" \
      vite.config.ts && \
    grep -q "@sveltejs/adapter-node" vite.config.ts && \
    sed -i "s|const STATIC_DIRS = \['.vercel/output/static', 'build'\];|const STATIC_DIRS = ['build/client'];|" \
      scripts/check-service-worker.mjs && \
    grep -q "'build/client'" scripts/check-service-worker.mjs

RUN npm run build

FROM gcr.io/distroless/nodejs24-debian12:nonroot

COPY --from=build /app/build /app/build
COPY --from=build /app/node_modules /app/node_modules

WORKDIR /app

EXPOSE 3000

CMD ["build"]
