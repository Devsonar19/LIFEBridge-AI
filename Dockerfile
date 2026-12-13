# Stage 1: Build Flutter Web release bundle
FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

ARG GEMINI_API_KEY=""
ARG GEMINI_MODEL="gemini-2.5-flash"
ARG GEMINI_PROXY_URL=""

RUN flutter build web --release \
  --dart-define=GEMINI_API_KEY=${GEMINI_API_KEY} \
  --dart-define=GEMINI_MODEL=${GEMINI_MODEL} \
  --dart-define=GEMINI_PROXY_URL=${GEMINI_PROXY_URL}

# Stage 2: Serve static bundle via hardened Nginx with gzip & SPA routing
FROM nginx:alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
