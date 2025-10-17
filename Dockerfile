FROM node:20-alpine

WORKDIR /usr/src/app

# Install build dependencies (native modules if needed)
RUN apk add --no-cache python3 make g++

# Copy manifests and install deps (include dev deps to build, prune later)
COPY package*.json ./
RUN npm ci || npm install

# Copy source
COPY tsconfig.json ./
COPY src ./src
COPY config ./config
COPY README.md ./
COPY .env.example ./

# Build TypeScript
RUN npm run build

# Prune dev deps for slimmer image
RUN npm prune --omit=dev

EXPOSE 8080

CMD ["node", "dist/index.js"]