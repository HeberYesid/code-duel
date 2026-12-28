FROM maven:3.9-eclipse-temurin-17-alpine AS build
WORKDIR /app
COPY backend/pom.xml .
RUN mvn dependency:go-offline -B
COPY backend/src ./src
COPY frontend ./src/main/resources/static
RUN mvn clean package -DskipTests

FROM eclipse-temurin:17-jre-alpine
RUN apk add --no-cache python3 && addgroup -S duel && adduser -S -G duel duel
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
USER duel
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
