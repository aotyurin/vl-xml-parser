#!/usr/bin/env fish

echo "========================================="
echo " JMH + Valhalla benchmark runner (fish)"
echo "========================================="

# --- CONFIG ---
set JDK_PATH /opt/jdk-26
set JAR_NAME target/vl-xml-parser-1.0-SNAPSHOT.jar
set BENCHMARK XmlParserBenchmark
set TIMESTAMP (date +"%Y-%m-%d_%H-%M-%S")

# --- ENV ---
set -x JAVA_HOME $JDK_PATH
set -x PATH $JAVA_HOME/bin $PATH

echo ""
echo "Using JAVA_HOME = $JAVA_HOME"
echo "Java version:"
java -version
echo "Maven version:"
mvn -v

echo ""
echo "Cleaning & building project..."
mvn clean package
or begin
    echo "BUILD FAILED"
    exit 1
end

if not test -f $JAR_NAME
    echo "ERROR: JAR not found: $JAR_NAME"
    exit 1
end

# --- OUTPUT DIR ---
set OUT_DIR jmh-results/$TIMESTAMP
mkdir -p $OUT_DIR

echo ""
echo "Results will be saved to: $OUT_DIR"
echo ""

# --- RUN ---
echo "Running JMH..."
java \
  --enable-preview \
  -XX:+UnlockExperimentalVMOptions \
  -jar $JAR_NAME \
  -rf csv \
  -rff $OUT_DIR/results.csv \
  $BENCHMARK | tee $OUT_DIR/console.log

echo ""
echo "========================================="
echo " Benchmark finished"
echo " CSV:     $OUT_DIR/results.csv"
echo " Console: $OUT_DIR/console.log"
echo "========================================="
