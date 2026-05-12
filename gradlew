#!/bin/sh

# Gradle wrapper script

JAVA_HOME=${JAVA_HOME:-/usr/lib/jvm/java-17-openjdk-amd64}
JAVA_CMD="${JAVA_HOME}/bin/java"

if [ ! -f "$JAVA_CMD" ]; then
    JAVA_CMD="java"
fi

# Find the project root
PRG="$0"
while [ -h "$PRG" ]; do
    ls=`ls -ld "$PRG"`
    link=`expr "$ls" : '.*-> \(.*\)$'`
    if expr "$link" : '/.*' > /dev/null; then
        PRG="$link"
    else
        PRG=`dirname "$PRG"`/"$link"
    fi
done

PROJECT_ROOT=`dirname "$PRG"`

# Run Gradle
exec "$JAVA_CMD" -cp "${PROJECT_ROOT}/gradle/wrapper/gradle-wrapper.jar" org.gradle.wrapper.GradleWrapperMain "$@"
