#FROM openjdk-21-jre:latest
FROM eclipse-temurin:21-jre-alpine  
#WORKDIR /startup
ARG JAR_FILE=target/*.jar
#COPY target/startup-0.0.1-SNAPSHOT.jar startup.jar
COPY ${JAR_FILE} app.jar
EXPOSE 8080

#ENTRYPOINT ["java", "-jar", "startup.jar"]
ENTRYPOINT ["java","-jar","/app.jar"]

VOLUME /tmp
ARG JAR_FILE=target/*.jar
COPY ${JAR_FILE} app.jar
ENTRYPOINT ["java","-jar","/app.jar"]