# SelahFinance API · imagen para la nube (Railway, Render, Fly, VPS…).
# Construir:  docker build -t selah-api backend
# Ejecutar:   docker run -p 8080:8080 -e JWT_SECRET=... -e DB_URL=jdbc:postgresql://host:5432/db -e DB_USER=... -e DB_PASSWORD=... selah-api

# ---- 1) Compilación y extracción (arranque rápido en CPU limitada)
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
# Las pruebas (incluida ArchUnit) se corren antes, en local/CI; aquí solo se empaqueta y desempaqueta.
RUN mvn -B -q -DskipTests package \
    && mv target/selah-finance-api-*.jar app.jar \
    && java -Djarmode=tools -jar app.jar extract --destination extracted

# ---- 2) Ejecución (JRE mínimo, usuario sin privilegios)
FROM eclipse-temurin:17-jre
RUN useradd --system --no-create-home selah
WORKDIR /app
COPY --from=build /app/extracted/ ./
USER selah

# Pensado para ~512 MB RAM / 0.1 vCPU (Render Free): heap acotado, SerialGC y sin escaneo de JAR anidados.
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=60 -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -Xss512k"
ENV SPRING_DATASOURCE_HIKARI_MAXIMUM_POOL_SIZE=3
ENV SPRING_DATASOURCE_HIKARI_MINIMUM_IDLE=1
# En la nube la red puede tardar unos segundos: Flyway reintenta (5 x 3 s) sin bloquear 5 min si falta algo.
ENV SPRING_FLYWAY_CONNECT_RETRIES=5
ENV SPRING_FLYWAY_CONNECT_RETRIES_INTERVAL=3s
ENV SPRING_JMX_ENABLED=false

EXPOSE 8080
# El puerto lo toma de la variable PORT (Render/Railway la definen solas; por defecto 8080).
ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "app.jar"]
