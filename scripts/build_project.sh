#!/usr/bin/env bash
set -euo pipefail

command -v java >/dev/null
command -v mvn >/dev/null

# Maven resolves the Java dependencies declared in pom.xml and produces the JAR.
mvn clean package

echo "Build completed: target/index-advisor-1.0.0.jar"
