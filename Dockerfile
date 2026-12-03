FROM gradle:8.10-jdk17 AS build
USER root
WORKDIR /workspace
COPY . .
RUN chmod +x gradlew && ./gradlew installDist --no-daemon

FROM eclipse-temurin:17-jre AS runtime
RUN groupadd --gid 10001 booking \
    && useradd --uid 10001 --gid booking --no-create-home --shell /usr/sbin/nologin booking
WORKDIR /app
COPY --from=build --chown=booking:booking /workspace/build/install/lab-booking/ /app/
RUN mkdir /app/data && chown booking:booking /app/data && chmod +x /app/bin/lab-booking
VOLUME ["/app/data"]
USER booking
ENTRYPOINT ["/app/bin/lab-booking"]
CMD ["--help"]
