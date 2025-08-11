#!/bin/bash

# Tomcat Environment Configuration for Vaadin Clustering - Node 2
# Place this file in $CATALINA_HOME/bin/setenv.sh for the second instance

# JVM Memory Settings
export JAVA_OPTS="$JAVA_OPTS -Xms512m -Xmx2048m -XX:MetaspaceSize=256m -XX:MaxMetaspaceSize=512m"

# Garbage Collection Settings
export JAVA_OPTS="$JAVA_OPTS -XX:+UseG1GC -XX:MaxGCPauseMillis=200"

# JVM Route for clustering (different for each instance)
export JAVA_OPTS="$JAVA_OPTS -DjvmRoute=tomcat2"

# Server instance identifier
export JAVA_OPTS="$JAVA_OPTS -Dserver.instance=tomcat2"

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
# export JAVA_OPTS="$JAVA_OPTS -Xdebug -Xrunjdwp:transport=dt_socket,address=8001,server=y,suspend=n"

# JMX monitoring (optional) - different port for node 2
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote"
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote.port=9998"
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote.authenticate=false"
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote.ssl=false"

# Catalina options
export CATALINA_OPTS="$CATALINA_OPTS -server"

echo "Tomcat environment configured for Vaadin clustering - Node 2"
echo "JVM Route: tomcat2"
echo "Memory: 512m-2048m"
echo "GC: G1GC"

