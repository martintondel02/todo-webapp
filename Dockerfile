# Stage 1: Build the React client
FROM node:20-alpine as client-build
WORKDIR /app/client
COPY client/package*.json ./
RUN npm install --legacy-peer-deps
COPY client/ ./
RUN npm run build

# Stage 2: Build the Node server
FROM node:20-alpine as server-build
RUN apk add --no-cache openssl
WORKDIR /app/server
COPY server/package*.json ./
COPY server/prisma ./prisma/
RUN npm install
COPY server/ ./
RUN npm run build

# Stage 3: Production environment
FROM node:20-alpine
RUN apk add --no-cache openssl
WORKDIR /app/server

# Copy server artifacts
COPY --from=server-build /app/server/package*.json ./
COPY --from=server-build /app/server/node_modules ./node_modules
COPY --from=server-build /app/server/dist ./dist
COPY --from=server-build /app/server/prisma ./prisma

# Copy client artifacts
COPY --from=client-build /app/client/dist /app/client/dist

# Expose port and start server
EXPOSE 3000
CMD npx prisma migrate deploy && npm start
