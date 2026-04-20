FROM node:22-alpine

WORKDIR /app

COPY package.json /app/
COPY tsconfig.json /app/

COPY public/ /app/public

RUN yarn install

COPY src/ /app/src

EXPOSE 3000

CMD ["yarn", "start"]