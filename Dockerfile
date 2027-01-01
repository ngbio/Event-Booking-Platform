FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /app

COPY SpringEventBookingPlatform/pom.xml .
COPY SpringEventBookingPlatform/src ./src

RUN mvn clean package -DskipTests

FROM tomcat:10.1-jdk17-temurin

# Docker stops Tomcat by signal. Only expose the HTTP listener.
RUN sed -i -e 's/<Server port="8005"/<Server port="-1"/' \
    -e 's|<Connector port="8080" protocol="HTTP/1.1"|& maxThreads="30" minSpareThreads="5" acceptCount="50"|' "$CATALINA_HOME/conf/server.xml" \
    && grep -q '<Server port="-1"' "$CATALINA_HOME/conf/server.xml" \
    && grep -q 'port="8080".*maxThreads="30"' "$CATALINA_HOME/conf/server.xml"

# Send JULI logs, including localhost listener exceptions, to container stderr.
RUN printf '%s\n' 'handlers = java.util.logging.ConsoleHandler' \
    '.handlers = java.util.logging.ConsoleHandler' \
    '.level = INFO' \
    'java.util.logging.ConsoleHandler.formatter = org.apache.juli.OneLineFormatter' \
    > "$CATALINA_HOME/conf/logging.properties"

RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=build /app/target/*.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080

CMD ["catalina.sh", "run"]
