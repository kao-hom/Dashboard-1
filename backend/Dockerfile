FROM node:20-alpine
RUN apk add --no-cache mariadb-client
WORKDIR /app
COPY package.json .
RUN npm install --production
COPY server.js .
COPY schema.sql .
EXPOSE 3001
CMD ["node", "server.js"]
