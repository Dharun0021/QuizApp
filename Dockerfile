# ==========================================
# Stage 1: Build the React Application
# ==========================================
FROM node:20-alpine AS builder

WORKDIR /app

# Copy package files first for better Docker layer caching
COPY package*.json ./

# Install dependencies
RUN npm install

# Copy remaining source code and build production bundle
COPY . .
RUN npm run build

# ==========================================
# Stage 2: Serve with Lightweight NGINX
# ==========================================
FROM nginx:alpine

# Remove default nginx static assets
RUN rm -rf /usr/share/nginx/html/*

# Copy built React files from Stage 1
# NOTE: If your project uses Vite, change /app/build to /app/dist
COPY --from=builder /app/build /usr/share/nginx/html

# Custom NGINX config to support React Router (SPA fallback to index.html)
RUN echo 'server { \
    listen 80; \
    location / { \
        root /usr/share/nginx/html; \
        index index.html index.htm; \
        try_files $uri $uri/ /index.html; \
    } \
}' > /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]