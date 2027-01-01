FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /app

COPY SpringEventBookingPlatform/pom.xml .
COPY SpringEventBookingPlatform/src ./src

RUN mvn clean package -DskipTests

FROM tomcat:10.1-jdk17-temurin

# Preserve Tomcat's default connection timeout and redirect port.
RUN sed -i 's|<Connector port="8080" protocol="HTTP/1.1"|& maxThreads="30" minSpareThreads="5" acceptCount="50"|' "$CATALINA_HOME/conf/server.xml" \
    && grep -q 'port="8080".*maxThreads="30"' "$CATALINA_HOME/conf/server.xml"

RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=build /app/target/*.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080

CMD ["catalina.sh", "run"]
