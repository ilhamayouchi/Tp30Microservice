FROM eclipse-temurin:17-jre
WORKDIR /App
COPY target/Point-of-sale-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 8282
USER 10001:10001
ENTRYPOINT ["java", "-jar", "app.jar"]
