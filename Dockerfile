# Flink with Paimon + StarRocks connectors (matches production v3)
# Versions: Flink 1.19.1, Paimon 1.3.1, StarRocks connector 1.2.14
FROM flink:1.19.1

# Paimon connector (matches production)
RUN curl -fL -o /opt/flink/lib/paimon-flink-1.19-1.3.1.jar \
    https://repo1.maven.org/maven2/org/apache/paimon/paimon-flink-1.19/1.3.1/paimon-flink-1.19-1.3.1.jar

# Hadoop client (required for filesystem catalog)
RUN curl -fL -o /opt/flink/lib/hadoop-client-api-3.3.6.jar \
    https://repo1.maven.org/maven2/org/apache/hadoop/hadoop-client-api/3.3.6/hadoop-client-api-3.3.6.jar && \
    curl -fL -o /opt/flink/lib/hadoop-client-runtime-3.3.6.jar \
    https://repo1.maven.org/maven2/org/apache/hadoop/hadoop-client-runtime/3.3.6/hadoop-client-runtime-3.3.6.jar

# Commons logging (required by Hadoop)
RUN curl -fL -o /opt/flink/lib/commons-logging-1.2.jar \
    https://repo1.maven.org/maven2/commons-logging/commons-logging/1.2/commons-logging-1.2.jar

# StarRocks Stream Load connector (matches production)
RUN curl -fL -o /opt/flink/lib/flink-connector-starrocks-1.2.14_flink-1.19.jar \
    https://repo1.maven.org/maven2/com/starrocks/flink-connector-starrocks/1.2.14_flink-1.19/flink-connector-starrocks-1.2.14_flink-1.19.jar

# Set permissions
RUN chmod 644 /opt/flink/lib/*.jar

# Create warehouse directory
RUN mkdir -p /opt/flink/paimon-warehouse
