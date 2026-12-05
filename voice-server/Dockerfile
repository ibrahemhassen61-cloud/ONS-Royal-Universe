FROM node:22-bookworm-slim
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY scripts/install-zego-sdk.mjs ./scripts/
RUN npm run install:zego
COPY server.mjs api.mjs issuer.mjs account-ids.mjs vip-ids.mjs vip-ids.json noble-ids.mjs noble-ids.json ./
USER node
EXPOSE 8080
CMD ["node", "server.mjs"]
