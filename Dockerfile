FROM tomcat:9-jdk17-temurin AS build
WORKDIR /app
ADD https://repo1.maven.org/maven2/org/apache/ant/ant/1.10.15/ant-1.10.15.jar /opt/ant.jar
COPY lib lib
COPY src/java src
COPY web web
RUN mkdir -p web/WEB-INF/lib web/WEB-INF/classes \
 && cp lib/*.jar web/WEB-INF/lib/ \
 && javac -encoding UTF-8 -cp "$CATALINA_HOME/lib/*" -d web/WEB-INF/classes $(find src -name '*.java') \
 && java -cp "$CATALINA_HOME/lib/*:$CATALINA_HOME/bin/tomcat-juli.jar:/opt/ant.jar:web/WEB-INF/classes" org.apache.jasper.JspC -webapp web -d jsp -webxml web/WEB-INF/web.xml \
 && javac -encoding UTF-8 -cp "$CATALINA_HOME/lib/*:web/WEB-INF/classes" -d web/WEB-INF/classes $(find jsp -name '*.java')

FROM tomcat:9-jre17-temurin
ENV TZ=Asia/Jakarta
ENV CATALINA_OPTS="-XX:+UseSerialGC -XX:MaxRAMPercentage=50 -XX:TieredStopAtLevel=1"
RUN sed -i 's/port="8005"/port="-1"/' /usr/local/tomcat/conf/server.xml
COPY --from=build /app/web /usr/local/tomcat/webapps/ROOT
EXPOSE 8080
