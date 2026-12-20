FROM busybox:1.37.0@sha256:5b0da975d434fb4475a57a353c505122dffbe8b066b7414a3a4391e20bc41028 AS unpack

ADD https://downloads.apache.org/tika/4.3.0/tika-app-4.3.0.zip /tmp/tika.zip

RUN echo "f5a54606a384f9658c33227630e7daa40589cfc74d852749c726a8bfbbcf6bb6566f4cb77880c1697b7e0eed3f1d5fa510bb1ffc9249793282b8239513036a61  /tmp/tika.zip" | sha512sum -c - \
    && mkdir -p /opt/tika \
    && unzip -q /tmp/tika.zip -d /opt/tika

FROM eclipse-temurin:21-jre-noble@sha256:db4cf61361c5cea7f09b6bbfecfc909f5be488e00f8fb03a17c4426df1e05a25

WORKDIR /opt/tika

COPY --from=unpack /opt/tika/ ./

USER 1001:1001

ENTRYPOINT ["java", "-jar", "tika-app-4.3.0.jar"]

CMD ["--help"]
