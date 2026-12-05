FROM node:22-bookworm-slim
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY scripts/install-zego-sdk.mjs ./scripts/
RUN npm run install:zego
COPY server.mjs api.mjs issuer.mjs ./
USER node
EXPOSE 8080
CMD ["node", "server.mjs"]
