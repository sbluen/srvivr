FROM eclipse-temurin:8-jdk

WORKDIR /srvivr/backend

COPY . .

RUN mkdir -p build/classes \
    && javac -cp "lib/*" -d build/classes $(find src -name '*.java')

EXPOSE 3001

CMD ["java", "-cp", "build/classes:lib/*", "com.srvivr.heatserver.Main"]
