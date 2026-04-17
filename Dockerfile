# Stage 1: Build the application
FROM node:18-alpine AS builder

WORKDIR /app

# Copy package files and install dependencies
COPY package.json package-lock.json* yarn.lock* ./
RUN if [ -f yarn.lock ]; then yarn install; else npm install; fi

# Copy source code and build
COPY . .
RUN npm run browserify

# Stage 2: Serve the application with Nginx
FROM nginx:alpine

# Remove default nginx static assets
RUN rm -rf /usr/share/nginx/html/*

# Copy static assets from the builder stage
# We copy index.html to the root, and dist/ and fonts/ directories as well
COPY --from=builder /app/index.html /usr/share/nginx/html/
COPY --from=builder /app/dist /usr/share/nginx/html/dist/
COPY --from=builder /app/fonts /usr/share/nginx/html/fonts/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
