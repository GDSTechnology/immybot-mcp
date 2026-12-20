FROM node:26.15.1-alpine AS builder

WORKDIR /app

# Copy package files
COPY package*.json ./
# GDS: the ImmyBot client is vendored as a workspace package, so npm ci needs
# only the public registry (no GitHub Packages token, no BuildKit secret).
COPY packages/node-immybot/package.json ./packages/node-immybot/

RUN npm ci --ignore-scripts

# Copy source and build (builds packages/node-immybot first, then the server)
COPY . .
RUN npm run build

# Prune dev dependencies
RUN npm prune --omit=dev

# Production stage
FROM node:26.15.1-alpine

WORKDIR /app

# Set production environment
ENV NODE_ENV=production
ENV AUTH_MODE=gateway
ENV MCP_HTTP_PORT=8080
ENV LOG_LEVEL=info

# Create non-root user
RUN addgroup -g 1001 -S mcp && adduser -u 1001 -S mcp -G mcp

# Copy built application
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./
# node_modules/@gdstechnology/node-immybot is a workspace symlink to this folder.
COPY --from=builder /app/packages/node-immybot/package.json ./packages/node-immybot/package.json
COPY --from=builder /app/packages/node-immybot/LICENSE ./packages/node-immybot/LICENSE
COPY --from=builder /app/packages/node-immybot/dist ./packages/node-immybot/dist

# Set ownership
RUN chown -R mcp:mcp /app

# OCI labels and build provenance (GDS: scripts/build-image.sh passes these)
ARG VERSION="unknown"
ARG COMMIT_SHA="unknown"
ARG BUILD_DATE="unknown"
LABEL org.opencontainers.image.source=https://github.com/GDSTechnology/immybot-mcp
LABEL org.opencontainers.image.description="MCP server for ImmyBot - Windows endpoint management and software deployment automation"
LABEL org.opencontainers.image.licenses=Apache-2.0
LABEL org.opencontainers.image.vendor="GDS Technology (fork of WYRE Technology immybot-mcp)"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.revision="${COMMIT_SHA}"
LABEL org.opencontainers.image.created="${BUILD_DATE}"
LABEL io.modelcontextprotocol.server.name="io.github.GDSTechnology/immybot-mcp"
ENV GDS_VERSION="${VERSION}" \
    GDS_COMMIT_SHA="${COMMIT_SHA}" \
    GDS_BUILD_DATE="${BUILD_DATE}"

# Switch to non-root user
USER mcp

# Expose port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD node -e "const http = require('http'); \
    http.get('http://localhost:8080/health', (res) => { \
      process.exit(res.statusCode === 200 ? 0 : 1); \
    }).on('error', () => process.exit(1));"

# Start server
CMD ["node", "dist/index.js"]