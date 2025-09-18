# Multi-stage build for Trello Manager CLI
FROM alpine:latest as builder

# Install build dependencies
RUN apk add --no-cache \
    bash \
    curl \
    jq \
    shellcheck \
    yamllint \
    git

# Create app directory
WORKDIR /app

# Copy scripts and documentation
COPY scripts/ /app/scripts/
COPY docs/ /app/docs/
COPY .env.example /app/.env.example

# Create version file
RUN echo "Version: ${VERSION:-dev}" > /app/VERSION

# Final stage
FROM alpine:latest

# Install runtime dependencies
RUN apk add --no-cache \
    bash \
    curl \
    jq \
    ca-certificates

# Create non-root user
RUN addgroup -g 1001 -S trello && \
    adduser -u 1001 -S trello -G trello

# Set working directory
WORKDIR /opt/trello-manager

# Copy from builder stage
COPY --from=builder /app/scripts/ ./scripts/
COPY --from=builder /app/docs/ ./docs/
COPY --from=builder /app/.env.example ./
COPY --from=builder /app/VERSION ./

# Create directories for config and cache
RUN mkdir -p /etc/trello /var/cache/trello /var/log/trello && \
    chown -R trello:trello /opt/trello-manager /etc/trello /var/cache/trello /var/log/trello

# Switch to non-root user
USER trello

# Add to PATH
ENV PATH="/opt/trello-manager/scripts:$PATH"

# Create entrypoint script
RUN echo '#!/bin/bash' > /opt/trello-manager/entrypoint.sh && \
    echo 'exec /opt/trello-manager/scripts/trello_manager.sh "$@"' >> /opt/trello-manager/entrypoint.sh && \
    chmod +x /opt/trello-manager/entrypoint.sh

# Set entrypoint
ENTRYPOINT ["/opt/trello-manager/entrypoint.sh"]

# Default command
CMD ["--help"]

# Labels
LABEL maintainer="Trello Manager CLI Team"
LABEL description="Production-ready CLI for Trello operations"
LABEL version="${VERSION:-dev}"
