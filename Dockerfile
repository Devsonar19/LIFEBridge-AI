# Stage 1: Build Flutter Web release bundle
FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

ARG GEMINI_API_KEY=""
ARG GEMINI_MODEL="gemini-2.5-flash"

RUN flutter build web --release \
  --dart-define=GEMINI_API_KEY=${GEMINI_API_KEY} \
  --dart-define=GEMINI_MODEL=${GEMINI_MODEL}

# Stage 2: Serve static bundle via lightweight Nginx
FROM nginx:alpine

COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
