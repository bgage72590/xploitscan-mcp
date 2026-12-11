# Lets Glama (and anyone else) build and start the server without guessing.
# dist/index.js is the same file npm publishes as xploitscan-mcp@1.9.4.
# The MCP SDK is its only runtime dependency and is installed from npm.
FROM node:20-alpine
WORKDIR /app
COPY package.json ./
RUN npm install --omit=dev --no-audit --no-fund
COPY dist/index.js ./dist/index.js
COPY LICENSE NOTICE THIRD_PARTY_NOTICES README.md ./
ENTRYPOINT ["node", "dist/index.js"]
