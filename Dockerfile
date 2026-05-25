# Use official Node.js LTS image
FROM node:20-alpine

# Set working directory inside the container
WORKDIR /app

# Copy package files first for better layer caching
COPY package*.json ./

# Install all dependencies (including devDependencies for nodemon)
RUN npm install

# Copy the rest of the application source
COPY . .

# Expose the application port (value passed from docker-compose build args)
ARG APP_PORT=3000
EXPOSE ${APP_PORT}

# Set NODE_ENV to production
ENV NODE_ENV=development

# Start the application with nodemon for live reloading
CMD ["npx", "nodemon", "app.js"]
