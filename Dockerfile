# Stage 1: Build Astro static site
FROM node:22-alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# Stage 2: Serve with nginx
FROM nginx:alpine

# Remove default nginx config
RUN rm /etc/nginx/conf.d/default.conf

# Copy custom nginx config
COPY nginx.conf /etc/nginx/conf.d/cloudflow.conf

# Copy built site
COPY --from=builder /app/dist /usr/share/nginx/html

# Copy kintsugi manifest for the sidecar to read
COPY --from=builder /app/kintsugi.json /usr/share/nginx/html/kintsugi.json

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
