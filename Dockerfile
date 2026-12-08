FROM node:22-alpine AS build

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY prisma ./prisma
RUN npx prisma generate

COPY tsconfig.json index.html ./
COPY src ./src
COPY public ./public
COPY server.mjs ./server.mjs
COPY server-preload.mjs server-enhancements.mjs permissions-enhancements.mjs invoice-create-enhancements.mjs patient-import-enhancements.mjs employee-enhancements.mjs ocr-enhancements.mjs pdf-enhancements.mjs auth-enhancements.mjs procurement-enhancements.mjs ./

RUN npm run build

FROM node:22-alpine AS runtime

WORKDIR /app
ENV NODE_ENV=production
ENV PORT=3000

COPY package*.json ./
RUN npm install --omit=dev

COPY prisma ./prisma
RUN npx prisma generate

COPY --from=build /app/dist ./dist
COPY server.mjs server-preload.mjs server-enhancements.mjs permissions-enhancements.mjs invoice-create-enhancements.mjs patient-import-enhancements.mjs employee-enhancements.mjs ocr-enhancements.mjs pdf-enhancements.mjs auth-enhancements.mjs procurement-enhancements.mjs ./

EXPOSE 3000

CMD ["sh", "-c", "npx prisma db push --accept-data-loss=false && node --import ./server-preload.mjs server.mjs"]
