# Runtime-only image (multi-arch: amd64 + arm64). The JAR is built by Maven before docker build.
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY target/shopcalc.jar /app/shopcalc.jar
ENV REG_NO=unknown
EXPOSE 8080
USER 1000
ENTRYPOINT ["java", "-jar", "/app/shopcalc.jar"]
