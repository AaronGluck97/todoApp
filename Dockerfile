FROM node:22-bookworm-slim AS frontend
WORKDIR /src/todo-fe
COPY todo-fe/package*.json ./
RUN npm ci
COPY todo-fe/ ./
COPY todo-be/src/types/ /src/todo-be/src/types/
RUN npm run build

FROM node:22-bookworm-slim
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends python3 make g++ && rm -rf /var/lib/apt/lists/*
COPY todo-be/package*.json ./
RUN npm ci
COPY todo-be/ ./
RUN npm run build && npm prune --omit=dev
COPY --from=frontend /src/todo-fe/dist /app/web
ENV PORT=3001 TODO_DB_PATH=/app-data/todos.db TODO_STATIC_DIR=/app/web
EXPOSE 3001
CMD ["node", "dist/server.js"]
