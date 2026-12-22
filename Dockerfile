# Runtime-only image: the JAR is built by Maven (Jenkins / GitHub Actions) before docker build.
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY target/shopcalc.jar /app/shopcalc.jar
ENV REG_NO=unknown
EXPOSE 8080
USER 1000
ENTRYPOINT ["java", "-jar", "/app/shopcalc.jar"]
