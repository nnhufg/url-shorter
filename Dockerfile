# ==========================================
# ЭТАП 1: BUILD
# Сборка Java-приложения
# ==========================================

FROM eclipse-temurin:26-jdk AS build

# Устанавливаем Maven
RUN apt-get update \
    && apt-get install -y maven \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

# Копируем конфигурацию Maven
COPY pom.xml .

# Загружаем зависимости
RUN mvn -B dependency:go-offline

# Копируем исходный код
COPY src ./src

# Собираем приложение и запускаем тесты
RUN mvn -B clean package


# ==========================================
# ЭТАП 2: RUNTIME
# Запуск готового приложения
# ==========================================

FROM eclipse-temurin:26-jre AS runtime

WORKDIR /app

# Создаём непривилегированного пользователя
RUN groupadd --system appgroup \
    && useradd --system --gid appgroup appuser \
    && mkdir -p /app/data \
    && chown -R appuser:appgroup /app

# Копируем только исполняемый JAR
COPY --from=build --chown=appuser:appgroup \
    /build/target/url-shorter-1.0-SNAPSHOT.jar \
    /app/app.jar

# Копируем конфигурацию
COPY --chown=appuser:appgroup config.properties /app/config.properties

# Постоянное хранение данных
VOLUME ["/app/data"]

# Запуск от обычного пользователя
USER appuser

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
