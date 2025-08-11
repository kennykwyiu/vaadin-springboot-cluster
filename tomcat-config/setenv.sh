#!/bin/bash

# Tomcat Environment Configuration for Vaadin Clustering
# Place this file in $CATALINA_HOME/bin/setenv.sh

# JVM Memory Settings
export JAVA_OPTS="$JAVA_OPTS -Xms512m -Xmx2048m -XX:MetaspaceSize=256m -XX:MaxMetaspaceSize=512m"

# Garbage Collection Settings
export JAVA_OPTS="$JAVA_OPTS -XX:+UseG1GC -XX:MaxGCPauseMillis=200"

# JVM Route for clustering (change for each instance)
export JAVA_OPTS="$JAVA_OPTS -DjvmRoute=tomcat1"

# Server instance identifier
export JAVA_OPTS="$JAVA_OPTS -Dserver.instance=tomcat1"

# Clustering and networking settings
export JAVA_OPTS="$JAVA_OPTS -Djava.net.preferIPv4Stack=true"
export JAVA_OPTS="$JAVA_OPTS -Djgroups.bind_addr=0.0.0.0"

# Session clustering settings
export JAVA_OPTS="$JAVA_OPTS -Dorg.apache.catalina.tribes.membership.McastService.address=228.0.0.4"
export JAVA_OPTS="$JAVA_OPTS -Dorg.apache.catalina.tribes.membership.McastService.port=45564"

# Vaadin production mode (set to true for production)
export JAVA_OPTS="$JAVA_OPTS -Dvaadin.productionMode=false"

# Security settings
export JAVA_OPTS="$JAVA_OPTS -Djava.security.egd=file:/dev/./urandom"

# Debugging (remove in production)
# export JAVA_OPTS="$JAVA_OPTS -Xdebug -Xrunjdwp:transport=dt_socket,address=8000,server=y,suspend=n"

# JMX monitoring (optional)
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote"
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote.port=9999"
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote.authenticate=false"
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote.ssl=false"

# Catalina options
export CATALINA_OPTS="$CATALINA_OPTS -server"

echo "Tomcat environment configured for Vaadin clustering"
echo "JVM Route: tomcat1"
echo "Memory: 512m-2048m"
echo "GC: G1GC"

