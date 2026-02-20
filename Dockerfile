# Viewplix — Flutter web build & serve
# Build: docker build -t viewplix .
# With API key: docker build --build-arg TMDB_API_KEY=your_key -t viewplix .
# Run:   docker run -p 8080:80 viewplix

FROM ghcr.io/cirruslabs/flutter:stable AS builder
ARG TMDB_API_KEY
WORKDIR /app
COPY pubspec.yaml pubspec.lock* ./
RUN flutter pub get
COPY . .
RUN if [ -n "$TMDB_API_KEY" ]; then \
      flutter build web --release --dart-define=TMDB_API_KEY="$TMDB_API_KEY"; \
    else \
      flutter build web --release; \
    fi

FROM nginx:alpine
COPY --from=builder /app/build/web /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
