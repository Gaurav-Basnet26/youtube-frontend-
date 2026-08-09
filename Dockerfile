# ============================================================
# Stage 1: Build the React/Vite application
# ============================================================

# Use Node.js 20 Alpine for building the frontend
FROM node:20-alpine AS builder

# Set the working directory inside the container
WORKDIR /app

# Copy package.json and package-lock.json
# These are copied separately to take advantage of Docker caching
COPY package*.json ./

# Install dependencies using the lock file
RUN npm ci

# Copy the frontend source code into the container
COPY . .

# Build-time argument for the backend API URL
# This can be supplied when the Docker image is built
ARG VITE_API_URL

# Make the build argument available to Vite
ENV VITE_API_URL=$VITE_API_URL

# Create the production React/Vite build
# The generated files will normally be placed in /app/dist
RUN npm run build


# ============================================================
# Stage 2: Serve the frontend using Nginx
# ============================================================

# Use lightweight Nginx Alpine image
FROM nginx:alpine

# Copy the production frontend files
# from the builder stage into Nginx's web directory
COPY --from=builder /app/dist /usr/share/nginx/html

# Replace the default Nginx configuration
# with our custom configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Document that Nginx listens on port 80
EXPOSE 80

# Start Nginx in the foreground
# This keeps the Docker container running
CMD ["nginx", "-g", "daemon off;"]