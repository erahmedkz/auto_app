# ============================================
# Auto Marketplace - Flutter Web Dockerfile
# ============================================
# Профессиональная армия Docker для Flutter Web
# ============================================

FROM debian:stable-slim AS build

# Устанавливаем зависимости
RUN apt-get update && apt-get install -y \
    curl \
    git \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    && rm -rf /var/lib/apt/lists/*

# Устанавливаем Flutter
ENV FLUTTER_HOME=/opt/flutter
ENV PATH="$FLUTTER_HOME/bin:$PATH"

RUN git clone https://github.com/flutter/flutter.git $FLUTTER_HOME \
    && cd $FLUTTER_HOME \
    && git checkout stable \
    && flutter config --no-analytics \
    && flutter precache --web \
    && flutter doctor -v

# Копируем исходники
WORKDIR /app
COPY pubspec.* ./
RUN flutter pub get

COPY . .

# Генерируем код и собираем
RUN flutter pub run build_runner build --delete-conflicting-outputs || true
RUN flutter build web --release --dart-define=SUPABASE_URL=${SUPABASE_URL} --dart-define=SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY}

# ============================================
# Production Stage - Nginx
# ============================================
FROM nginx:alpine AS production

# Копируем собранное приложение
COPY --from=build /app/build/web /usr/share/nginx/html

# Копируем конфигурацию nginx
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf

# Открываем порт
EXPOSE 80

# Healthcheck
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget --quiet --tries=1 --spider http://localhost/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
