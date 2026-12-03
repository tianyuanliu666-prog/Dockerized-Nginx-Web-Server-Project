# ==========================================
# Stage 1: Build-Time Validation
# ==========================================
FROM alpine:3.20 AS checker
WORKDIR /check
COPY index.html .
COPY nginx/default.conf .
# Verify that both files exist and are not empty
# The build fails if either file is missing or empty
RUN -test -s index.html && test -s default.conf


# ==========================================
# Stage 2: Production Nginx Image
# ==========================================
FROM nginx:1.26.2-alpine
EXPOSE 80
COPY index.html /usr/share/nginx/html/index.html
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

# Copy the startup logging script into the entrypoint directory
# Nginx automatically executes scripts in this directory during startup
COPY nginx/start-log.sh /docker-entrypoint.d/10-start-log.sh

RUN chmod +x /docker-entrypoint.d/10-start-log.sh

# ==========================================
# Health Check
# ==========================================

# Check Nginx availability every 30 seconds
# Allow 3 seconds for each health check
# Give Nginx 5 seconds to start before checking
# Mark the container as unhealthy after 3 consecutive failures
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1

