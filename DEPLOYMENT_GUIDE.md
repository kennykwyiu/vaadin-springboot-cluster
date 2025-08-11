# Vaadin 24 + Spring Boot 3.4.5 External Tomcat Clustering Deployment Guide

**Author:** Manus AI  
**Version:** 1.0  
**Date:** January 2025

## Table of Contents

1. [Overview](#overview)
2. [Prerequisites](#prerequisites)
3. [Application Architecture](#application-architecture)
4. [Building the Application](#building-the-application)
5. [Tomcat Configuration](#tomcat-configuration)
6. [Apache HTTP Server Configuration](#apache-http-server-configuration)
7. [Clustering Setup](#clustering-setup)
8. [Deployment Process](#deployment-process)
9. [Testing and Verification](#testing-and-verification)
10. [Troubleshooting](#troubleshooting)
11. [Production Considerations](#production-considerations)
12. [Monitoring and Maintenance](#monitoring-and-maintenance)

## Overview

This guide provides comprehensive instructions for deploying a Vaadin 24 application built with Spring Boot 3.4.5 on external Tomcat servers with clustering capabilities and Apache HTTP Server integration using AJP 1.3 connector. The configuration enables session sharing across multiple Tomcat instances, providing high availability and load distribution for enterprise-grade applications.

The architecture eliminates common issues associated with embedded session clustering solutions like Hazelcast, which can cause recursive reload problems in Vaadin applications. Instead, this setup leverages Tomcat's native clustering capabilities, which are specifically designed for servlet container environments and provide robust session replication without interfering with Vaadin's internal mechanisms.




## Prerequisites

Before proceeding with the deployment, ensure that your environment meets the following requirements:

### Software Requirements

- **Java Development Kit (JDK) 17 or later**: The application is built with Spring Boot 3.4.5, which requires Java 17 as the minimum version. Oracle JDK, OpenJDK, or Amazon Corretto are all suitable options.

- **Apache Maven 3.6.3 or later**: Required for building the application and managing dependencies. Ensure that Maven is properly configured with access to Maven Central and Vaadin repositories.

- **Apache Tomcat 10.1.x**: The application is designed for Tomcat 10.1.x series, which supports Jakarta EE 9+ specifications. Tomcat 9.x will not work due to namespace changes from javax to jakarta.

- **Apache HTTP Server 2.4.x**: Required for load balancing and serving static content. The mod_proxy_ajp module must be available and enabled.

### Hardware Requirements

For a production environment, the following minimum specifications are recommended per Tomcat instance:

- **CPU**: 4 cores minimum, 8 cores recommended
- **Memory**: 4GB RAM minimum, 8GB recommended
- **Storage**: 20GB available disk space for application files, logs, and temporary data
- **Network**: Gigabit Ethernet for cluster communication

### Network Configuration

The clustering setup requires specific network configurations:

- **Multicast Support**: The network infrastructure must support multicast communication for cluster member discovery. If multicast is not available, TCP-based discovery can be configured as an alternative.

- **Port Availability**: Ensure the following ports are available and not blocked by firewalls:
  - 8080, 8081: HTTP connectors for Tomcat instances
  - 8009, 8010: AJP connectors for Apache integration
  - 4000, 4001: Cluster communication ports
  - 45564: Multicast port for cluster membership
  - 228.0.0.4: Multicast address (configurable)

- **Firewall Configuration**: Configure firewalls to allow communication between cluster members and from Apache HTTP Server to Tomcat instances.

## Application Architecture

The application follows a multi-tier architecture designed for scalability and high availability:

### Frontend Layer

The frontend is built with Vaadin 24, providing a rich web application interface that communicates with the server through Vaadin's proprietary protocol. Vaadin handles client-server communication, UI state management, and provides a component-based development model that eliminates the need for traditional JavaScript development.

### Application Layer

The Spring Boot 3.4.5 application layer provides business logic, dependency injection, and integration with various Spring modules. The application is packaged as a WAR file for deployment to external Tomcat instances, with the embedded Tomcat server excluded from the final package.

### Session Management Layer

Session clustering is implemented using Tomcat's native DeltaManager, which provides in-memory session replication across cluster members. This approach ensures that user sessions remain available even if individual Tomcat instances fail, providing seamless failover capabilities.

### Load Balancing Layer

Apache HTTP Server acts as a reverse proxy and load balancer, distributing incoming requests across multiple Tomcat instances using the AJP 1.3 protocol. This configuration provides better performance than HTTP proxying and enables advanced features like sticky sessions and health checking.

### Clustering Communication

Cluster members communicate using Apache Tribes, Tomcat's clustering framework. The system uses multicast for member discovery and TCP for reliable session data replication. Each cluster member maintains a complete copy of all active sessions, ensuring no single point of failure.


## Building the Application

### Development Build

For development and testing purposes, build the application using the following Maven command:

```bash
mvn clean package
```

This command compiles the source code, runs tests, and packages the application as a WAR file in the `target` directory. The resulting file will be named `vaadin-springboot-cluster-1.0.0.war`.

### Production Build

For production deployment, use the production profile to enable Vaadin's production mode, which includes frontend optimization and minification:

```bash
mvn clean package -Pproduction
```

The production build process includes:

- Frontend compilation and optimization
- JavaScript and CSS minification
- Resource bundling and compression
- Removal of development-only dependencies

### Build Verification

After building, verify the WAR file structure:

```bash
jar -tf target/vaadin-springboot-cluster-1.0.0.war | head -20
```

Ensure that the WAR file contains:
- WEB-INF/web.xml with clustering configuration
- META-INF/context.xml with session manager settings
- Compiled Java classes in WEB-INF/classes
- Vaadin frontend resources in VAADIN directory

## Tomcat Configuration

### Installation and Setup

Download and install Apache Tomcat 10.1.x from the official Apache website. Extract the archive to your preferred location, typically `/opt/tomcat` on Linux systems or `C:\tomcat` on Windows.

### Server Configuration

Replace the default `server.xml` file with the provided cluster-enabled configuration. The key differences from a standard Tomcat configuration include:

#### AJP Connector Configuration

The AJP connector enables communication with Apache HTTP Server:

```xml
<Connector port="8009" protocol="AJP/1.3"
           connectionTimeout="600000"
           redirectPort="8443"
           maxThreads="200"
           minSpareThreads="10"
           enableLookups="false"
           acceptCount="100"
           debug="0"
           scheme="http"
           secure="false"
           allowedRequestAttributesPattern=".*"
           secretRequired="false"
           address="0.0.0.0" />
```

Key configuration parameters:

- **port**: AJP listening port (8009 for first instance, 8010 for second)
- **connectionTimeout**: Extended timeout for long-running Vaadin requests
- **allowedRequestAttributesPattern**: Allows all request attributes to pass through
- **secretRequired**: Disabled for simplicity (enable in production with shared secret)
- **address**: Binds to all interfaces for external access

#### Clustering Configuration

The clustering configuration enables session replication:

```xml
<Cluster className="org.apache.catalina.ha.tcp.SimpleTcpCluster"
         channelSendOptions="6">
  <Manager className="org.apache.catalina.ha.session.DeltaManager"
           expireSessionsOnShutdown="false"
           notifyListenersOnReplication="true"/>
  <!-- Additional cluster configuration -->
</Cluster>
```

The DeltaManager replicates all session changes to all cluster members, ensuring complete session availability across the cluster.

### Environment Configuration

The `setenv.sh` script configures JVM parameters for optimal performance:

#### Memory Settings

```bash
export JAVA_OPTS="$JAVA_OPTS -Xms512m -Xmx2048m -XX:MetaspaceSize=256m -XX:MaxMetaspaceSize=512m"
```

These settings provide:
- Initial heap size of 512MB
- Maximum heap size of 2GB
- Metaspace configuration for class metadata

#### Garbage Collection

```bash
export JAVA_OPTS="$JAVA_OPTS -XX:+UseG1GC -XX:MaxGCPauseMillis=200"
```

G1 garbage collector is recommended for applications with large heaps and low-latency requirements.

#### Clustering Parameters

```bash
export JAVA_OPTS="$JAVA_OPTS -DjvmRoute=tomcat1"
export JAVA_OPTS="$JAVA_OPTS -Dserver.instance=tomcat1"
```

The jvmRoute parameter must be unique for each cluster member and should match the engine configuration in server.xml.

### Multiple Instance Setup

For clustering, configure at least two Tomcat instances with different:

- Server shutdown ports (8005, 8006)
- HTTP connector ports (8080, 8081)
- AJP connector ports (8009, 8010)
- Cluster receiver ports (4000, 4001)
- JVM routes (tomcat1, tomcat2)

Copy the Tomcat installation to separate directories for each instance, or use different CATALINA_BASE directories with a shared CATALINA_HOME.


## Apache HTTP Server Configuration

### Module Requirements

Ensure the following Apache modules are enabled:

```bash
sudo a2enmod proxy
sudo a2enmod proxy_ajp
sudo a2enmod proxy_balancer
sudo a2enmod lbmethod_byrequests
sudo a2enmod headers
sudo a2enmod rewrite
```

These modules provide:
- **proxy**: Core proxy functionality
- **proxy_ajp**: AJP 1.3 protocol support
- **proxy_balancer**: Load balancing capabilities
- **lbmethod_byrequests**: Request-based load balancing algorithm
- **headers**: HTTP header manipulation
- **rewrite**: URL rewriting capabilities

### Virtual Host Configuration

Create a virtual host configuration file for the Vaadin application:

```apache
<VirtualHost *:80>
    ServerName vaadin-cluster.example.com
    DocumentRoot /var/www/html
    
    # Enable AJP proxy balancer
    ProxyPreserveHost On
    ProxyRequests Off
    
    # Define balancer with sticky sessions
    ProxyPass /balancer-manager !
    ProxyPass /vaadin-cluster balancer://vaadincluster/vaadin-cluster stickysession=JSESSIONID
    ProxyPassReverse /vaadin-cluster balancer://vaadincluster/vaadin-cluster
    
    # Balancer configuration
    <Proxy balancer://vaadincluster>
        # First Tomcat instance
        BalancerMember ajp://localhost:8009 route=tomcat1 retry=5
        # Second Tomcat instance  
        BalancerMember ajp://localhost:8010 route=tomcat2 retry=5
        
        # Load balancing method
        ProxySet lbmethod=byrequests
        
        # Health checking
        ProxySet hcmethod=GET
        ProxySet hcuri=/vaadin-cluster/actuator/health
    </Proxy>
    
    # Balancer manager (remove in production)
    <Location "/balancer-manager">
        SetHandler balancer-manager
        Require local
    </Location>
    
    # Static content optimization
    <LocationMatch "\.(css|js|png|jpg|jpeg|gif|ico|svg)$">
        ExpiresActive On
        ExpiresDefault "access plus 1 month"
        Header append Cache-Control "public"
    </LocationMatch>
    
    # Security headers
    Header always set X-Frame-Options "SAMEORIGIN"
    Header always set X-Content-Type-Options "nosniff"
    Header always set X-XSS-Protection "1; mode=block"
    
    # Logging
    ErrorLog ${APACHE_LOG_DIR}/vaadin-cluster-error.log
    CustomLog ${APACHE_LOG_DIR}/vaadin-cluster-access.log combined
</VirtualHost>
```

### SSL Configuration (Production)

For production environments, configure SSL termination at the Apache level:

```apache
<VirtualHost *:443>
    ServerName vaadin-cluster.example.com
    DocumentRoot /var/www/html
    
    # SSL Configuration
    SSLEngine on
    SSLCertificateFile /path/to/certificate.crt
    SSLCertificateKeyFile /path/to/private.key
    SSLCertificateChainFile /path/to/chain.crt
    
    # Modern SSL configuration
    SSLProtocol all -SSLv3 -TLSv1 -TLSv1.1
    SSLCipherSuite ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384
    SSLHonorCipherOrder off
    SSLSessionTickets off
    
    # HSTS header
    Header always set Strict-Transport-Security "max-age=63072000; includeSubDomains; preload"
    
    # Same proxy configuration as HTTP
    ProxyPreserveHost On
    ProxyRequests Off
    
    ProxyPass /vaadin-cluster balancer://vaadincluster/vaadin-cluster stickysession=JSESSIONID
    ProxyPassReverse /vaadin-cluster balancer://vaadincluster/vaadin-cluster
    
    <Proxy balancer://vaadincluster>
        BalancerMember ajp://localhost:8009 route=tomcat1 retry=5
        BalancerMember ajp://localhost:8010 route=tomcat2 retry=5
        ProxySet lbmethod=byrequests
    </Proxy>
</VirtualHost>
```

### AJP Security Considerations

For production deployments, implement AJP security measures:

#### Shared Secret Configuration

Configure a shared secret between Apache and Tomcat:

In Apache configuration:
```apache
BalancerMember ajp://localhost:8009 route=tomcat1 secret=your-secret-key
```

In Tomcat server.xml:
```xml
<Connector port="8009" protocol="AJP/1.3"
           secretRequired="true"
           secret="your-secret-key" />
```

#### Network Isolation

Bind AJP connectors to localhost or private network interfaces:

```xml
<Connector port="8009" protocol="AJP/1.3"
           address="127.0.0.1" />
```

#### Firewall Rules

Configure firewall rules to restrict AJP port access:

```bash
# Allow only Apache server to access AJP ports
sudo ufw allow from 127.0.0.1 to any port 8009
sudo ufw allow from 127.0.0.1 to any port 8010
```

## Clustering Setup

### Network Configuration

Clustering requires proper network configuration for member discovery and communication:

#### Multicast Configuration

The default configuration uses multicast for cluster member discovery:

- **Multicast Address**: 228.0.0.4
- **Multicast Port**: 45564
- **Network Interface**: Auto-detected (can be specified)

Verify multicast functionality:

```bash
# Test multicast sending
echo "test" | socat - UDP-DATAGRAM:228.0.0.4:45564,broadcast

# Test multicast receiving
socat UDP-RECV:45564,ip-add-membership=228.0.0.4:eth0 -
```

#### TCP Fallback Configuration

If multicast is not available, configure TCP-based discovery by modifying the cluster configuration:

```xml
<Membership className="org.apache.catalina.tribes.membership.StaticMembershipService">
    <Member className="org.apache.catalina.tribes.membership.StaticMember"
            port="4000"
            host="192.168.1.100"
            domain="cluster"
            uniqueId="{0,1,2,3,4,5,6,7,8,9}"/>
    <Member className="org.apache.catalina.tribes.membership.StaticMember"
            port="4001"
            host="192.168.1.101"
            domain="cluster"
            uniqueId="{0,1,2,3,4,5,6,7,8,9,10}"/>
</Membership>
```

### Session Replication Testing

Verify session replication functionality:

1. **Start both Tomcat instances**
2. **Access the application through Apache**
3. **Create session data** (use the test buttons in the application)
4. **Stop one Tomcat instance**
5. **Verify session persistence** through the remaining instance

Monitor cluster communication in Tomcat logs:

```bash
tail -f logs/catalina.out | grep -i "cluster\|session\|member"
```

### Performance Tuning

Optimize clustering performance with these configurations:

#### Channel Send Options

```xml
<Cluster className="org.apache.catalina.ha.tcp.SimpleTcpCluster"
         channelSendOptions="6">
```

Channel send options control replication behavior:
- **2**: Asynchronous replication
- **4**: Synchronous replication  
- **6**: Asynchronous with acknowledgment (recommended)
- **8**: Synchronous with acknowledgment

#### Replication Filters

Exclude static resources from replication:

```xml
<Valve className="org.apache.catalina.ha.tcp.ReplicationValve"
       filter=".*\.gif|.*\.js|.*\.jpeg|.*\.jpg|.*\.png|.*\.htm|.*\.html|.*\.css|.*\.txt"/>
```

#### Memory Management

Configure session manager for optimal memory usage:

```xml
<Manager className="org.apache.catalina.ha.session.DeltaManager"
         expireSessionsOnShutdown="false"
         notifyListenersOnReplication="true"
         maxInactiveInterval="1800"
         sessionIdLength="16"/>
```


## Deployment Process

### Step-by-Step Deployment

Follow these steps for a complete deployment:

#### 1. Prepare the Environment

```bash
# Create deployment directories
sudo mkdir -p /opt/tomcat/instance1
sudo mkdir -p /opt/tomcat/instance2
sudo mkdir -p /var/log/vaadin-cluster

# Set ownership and permissions
sudo chown -R tomcat:tomcat /opt/tomcat/
sudo chmod +x /opt/tomcat/*/bin/*.sh
```

#### 2. Deploy Tomcat Configurations

```bash
# Copy server configurations
cp tomcat-config/server.xml /opt/tomcat/instance1/conf/
cp tomcat-config/server-node2.xml /opt/tomcat/instance2/conf/server.xml
cp tomcat-config/context.xml /opt/tomcat/instance1/conf/
cp tomcat-config/context.xml /opt/tomcat/instance2/conf/

# Copy environment scripts
cp tomcat-config/setenv.sh /opt/tomcat/instance1/bin/
cp tomcat-config/setenv-node2.sh /opt/tomcat/instance2/bin/setenv.sh

# Make scripts executable
chmod +x /opt/tomcat/*/bin/setenv.sh
```

#### 3. Deploy Application WAR

```bash
# Copy WAR file to both instances
cp target/vaadin-springboot-cluster-1.0.0.war /opt/tomcat/instance1/webapps/
cp target/vaadin-springboot-cluster-1.0.0.war /opt/tomcat/instance2/webapps/

# Verify deployment
ls -la /opt/tomcat/*/webapps/
```

#### 4. Configure Apache HTTP Server

```bash
# Copy virtual host configuration
sudo cp apache-config/vaadin-cluster.conf /etc/apache2/sites-available/

# Enable the site
sudo a2ensite vaadin-cluster.conf

# Test Apache configuration
sudo apache2ctl configtest

# Reload Apache
sudo systemctl reload apache2
```

#### 5. Start Services

```bash
# Start Tomcat instances
sudo systemctl start tomcat-instance1
sudo systemctl start tomcat-instance2

# Verify startup
sudo systemctl status tomcat-instance1
sudo systemctl status tomcat-instance2

# Check application deployment
curl -I http://localhost:8080/vaadin-cluster/
curl -I http://localhost:8081/vaadin-cluster/
```

### Automated Deployment Script

Create a deployment script for consistent deployments:

```bash
#!/bin/bash
# deploy.sh - Automated deployment script

set -e

WAR_FILE="target/vaadin-springboot-cluster-1.0.0.war"
TOMCAT_INSTANCES=("/opt/tomcat/instance1" "/opt/tomcat/instance2")

echo "Starting deployment process..."

# Build application
echo "Building application..."
mvn clean package -Pproduction

# Stop Tomcat instances
echo "Stopping Tomcat instances..."
for instance in "${TOMCAT_INSTANCES[@]}"; do
    sudo systemctl stop $(basename $instance)
done

# Deploy WAR files
echo "Deploying WAR files..."
for instance in "${TOMCAT_INSTANCES[@]}"; do
    sudo rm -rf $instance/webapps/vaadin-cluster*
    sudo cp $WAR_FILE $instance/webapps/
    sudo chown tomcat:tomcat $instance/webapps/*.war
done

# Start Tomcat instances
echo "Starting Tomcat instances..."
for instance in "${TOMCAT_INSTANCES[@]}"; do
    sudo systemctl start $(basename $instance)
done

# Wait for startup
echo "Waiting for application startup..."
sleep 30

# Verify deployment
echo "Verifying deployment..."
for port in 8080 8081; do
    if curl -f -s http://localhost:$port/vaadin-cluster/ > /dev/null; then
        echo "Instance on port $port: OK"
    else
        echo "Instance on port $port: FAILED"
        exit 1
    fi
done

echo "Deployment completed successfully!"
```

## Testing and Verification

### Functional Testing

#### Basic Application Access

Test application accessibility through Apache:

```bash
# Test HTTP access
curl -I http://vaadin-cluster.example.com/vaadin-cluster/

# Test HTTPS access (if configured)
curl -I https://vaadin-cluster.example.com/vaadin-cluster/
```

#### Session Clustering Test

1. **Access the application** through Apache HTTP Server
2. **Create session data** using the test interface
3. **Note the server instance** displayed in the UI
4. **Stop the current server instance**
5. **Refresh the page** - session should persist on the other instance
6. **Verify session data** remains intact

#### Load Balancing Verification

Monitor load distribution:

```bash
# Check balancer status
curl http://localhost/balancer-manager

# Monitor access logs
tail -f /var/log/apache2/vaadin-cluster-access.log | grep -o 'route=[^"]*'
```

### Performance Testing

#### Load Testing with Apache Bench

```bash
# Basic load test
ab -n 1000 -c 10 http://vaadin-cluster.example.com/vaadin-cluster/

# Sustained load test
ab -n 10000 -c 50 -t 300 http://vaadin-cluster.example.com/vaadin-cluster/
```

#### JMeter Testing

Create a JMeter test plan for comprehensive testing:

1. **Thread Group**: 50 concurrent users
2. **Ramp-up Period**: 60 seconds
3. **Loop Count**: 100
4. **HTTP Request Sampler**: Target the application URL
5. **Cookie Manager**: Enable session handling
6. **Listeners**: Add response time and throughput graphs

### Monitoring and Logging

#### Application Logs

Monitor application logs for errors:

```bash
# Tomcat logs
tail -f /opt/tomcat/instance1/logs/catalina.out
tail -f /opt/tomcat/instance2/logs/catalina.out

# Application-specific logs
tail -f /opt/tomcat/instance1/logs/vaadin-cluster.log
```

#### Cluster Communication Logs

Monitor cluster communication:

```bash
# Filter cluster-related log entries
grep -i "cluster\|member\|session" /opt/tomcat/*/logs/catalina.out
```

#### Apache Logs

Monitor Apache access and error logs:

```bash
# Access logs
tail -f /var/log/apache2/vaadin-cluster-access.log

# Error logs
tail -f /var/log/apache2/vaadin-cluster-error.log
```

## Troubleshooting

### Common Issues and Solutions

#### Session Replication Not Working

**Symptoms**: Sessions are lost when switching between instances

**Diagnosis**:
```bash
# Check cluster membership
grep "Member added" /opt/tomcat/*/logs/catalina.out

# Verify multicast connectivity
netstat -g | grep 228.0.0.4
```

**Solutions**:
1. Verify firewall allows cluster ports (4000, 4001, 45564)
2. Check multicast routing: `route add -net 224.0.0.0 netmask 240.0.0.0 dev eth0`
3. Ensure unique jvmRoute values for each instance
4. Verify `<distributable/>` tag in web.xml

#### AJP Connection Failures

**Symptoms**: Apache cannot connect to Tomcat instances

**Diagnosis**:
```bash
# Test AJP connectivity
telnet localhost 8009
telnet localhost 8010

# Check Tomcat AJP connector status
netstat -tlnp | grep :8009
```

**Solutions**:
1. Verify AJP connector configuration in server.xml
2. Check firewall rules for AJP ports
3. Ensure Apache mod_proxy_ajp is enabled
4. Verify balancer member configuration

#### High Memory Usage

**Symptoms**: OutOfMemoryError or excessive garbage collection

**Diagnosis**:
```bash
# Monitor JVM memory usage
jstat -gc -t $(pgrep -f "instance1") 5s

# Heap dump analysis
jmap -dump:format=b,file=heap.hprof $(pgrep -f "instance1")
```

**Solutions**:
1. Increase heap size in setenv.sh
2. Tune garbage collection parameters
3. Implement session timeout policies
4. Monitor for memory leaks in application code

#### Vaadin Push Not Working

**Symptoms**: Real-time updates not functioning in clustered environment

**Solutions**:
1. Configure sticky sessions in Apache balancer
2. Ensure WebSocket support in load balancer
3. Consider using long polling instead of WebSocket
4. Verify push configuration in Vaadin application

### Diagnostic Commands

#### System Health Check

```bash
#!/bin/bash
# health-check.sh - System health verification

echo "=== Tomcat Instance Status ==="
systemctl status tomcat-instance1 tomcat-instance2

echo "=== Port Connectivity ==="
for port in 8080 8081 8009 8010; do
    if nc -z localhost $port; then
        echo "Port $port: OPEN"
    else
        echo "Port $port: CLOSED"
    fi
done

echo "=== Cluster Membership ==="
grep -h "Member added\|Member disappeared" /opt/tomcat/*/logs/catalina.out | tail -10

echo "=== Application Response ==="
for port in 8080 8081; do
    response=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:$port/vaadin-cluster/)
    echo "Instance $port: HTTP $response"
done

echo "=== Memory Usage ==="
for instance in instance1 instance2; do
    pid=$(pgrep -f $instance)
    if [ ! -z "$pid" ]; then
        echo "$instance (PID $pid):"
        ps -p $pid -o pid,vsz,rss,pmem
    fi
done
```

## Production Considerations

### Security Hardening

#### Tomcat Security

1. **Remove default applications**:
```bash
rm -rf /opt/tomcat/*/webapps/ROOT
rm -rf /opt/tomcat/*/webapps/docs
rm -rf /opt/tomcat/*/webapps/examples
rm -rf /opt/tomcat/*/webapps/host-manager
rm -rf /opt/tomcat/*/webapps/manager
```

2. **Configure security headers**:
```xml
<filter>
    <filter-name>httpHeaderSecurity</filter-name>
    <filter-class>org.apache.catalina.filters.HttpHeaderSecurityFilter</filter-class>
    <init-param>
        <param-name>hstsMaxAgeSeconds</param-name>
        <param-value>31536000</param-value>
    </init-param>
</filter>
```

3. **Implement access logging**:
```xml
<Valve className="org.apache.catalina.valves.AccessLogValve"
       directory="logs"
       prefix="access_log"
       suffix=".txt"
       pattern="%h %l %u %t &quot;%r&quot; %s %b %D" />
```

#### Apache Security

1. **Hide server information**:
```apache
ServerTokens Prod
ServerSignature Off
```

2. **Implement rate limiting**:
```apache
LoadModule evasive24_module modules/mod_evasive24.so
<IfModule mod_evasive24.c>
    DOSHashTableSize    2048
    DOSPageCount        20
    DOSPageInterval     1
    DOSSiteCount        50
    DOSSiteInterval     1
    DOSBlockingPeriod   600
</IfModule>
```

### Backup and Recovery

#### Database Backup

If using external databases, implement regular backups:

```bash
#!/bin/bash
# backup-db.sh - Database backup script

BACKUP_DIR="/backup/vaadin-cluster"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

# MySQL backup example
mysqldump -u backup_user -p vaadin_db > $BACKUP_DIR/vaadin_db_$DATE.sql

# Compress backup
gzip $BACKUP_DIR/vaadin_db_$DATE.sql

# Cleanup old backups (keep 30 days)
find $BACKUP_DIR -name "*.sql.gz" -mtime +30 -delete
```

#### Configuration Backup

```bash
#!/bin/bash
# backup-config.sh - Configuration backup script

BACKUP_DIR="/backup/vaadin-cluster/config"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

# Backup Tomcat configurations
tar -czf $BACKUP_DIR/tomcat-config_$DATE.tar.gz /opt/tomcat/*/conf/

# Backup Apache configurations
tar -czf $BACKUP_DIR/apache-config_$DATE.tar.gz /etc/apache2/sites-available/vaadin-cluster.conf

# Backup application WAR
cp /opt/tomcat/instance1/webapps/vaadin-springboot-cluster-*.war $BACKUP_DIR/
```

### Monitoring and Maintenance

#### JMX Monitoring

Enable JMX for monitoring Tomcat instances:

```bash
# Add to setenv.sh
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote"
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote.port=9999"
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote.authenticate=false"
export JAVA_OPTS="$JAVA_OPTS -Dcom.sun.management.jmxremote.ssl=false"
```

#### Log Rotation

Configure log rotation to prevent disk space issues:

```bash
# /etc/logrotate.d/vaadin-cluster
/opt/tomcat/*/logs/*.log {
    daily
    missingok
    rotate 30
    compress
    notifempty
    create 644 tomcat tomcat
    postrotate
        systemctl reload tomcat-instance1 tomcat-instance2
    endscript
}
```

#### Health Monitoring Script

```bash
#!/bin/bash
# monitor.sh - Continuous health monitoring

while true; do
    # Check application health
    for port in 8080 8081; do
        if ! curl -f -s http://localhost:$port/vaadin-cluster/actuator/health > /dev/null; then
            echo "$(date): Instance on port $port is unhealthy" >> /var/log/vaadin-cluster/health.log
            # Send alert notification
            mail -s "Vaadin Cluster Alert" admin@example.com < /dev/null
        fi
    done
    
    # Check cluster membership
    member_count=$(grep "Member added" /opt/tomcat/*/logs/catalina.out | tail -10 | wc -l)
    if [ $member_count -lt 2 ]; then
        echo "$(date): Cluster membership issue detected" >> /var/log/vaadin-cluster/health.log
    fi
    
    sleep 60
done
```

This comprehensive deployment guide provides all necessary information for successfully deploying and maintaining a Vaadin 24 application with Spring Boot 3.4.5 on external Tomcat servers with clustering and Apache HTTP Server integration. The configuration ensures high availability, session sharing, and optimal performance for enterprise environments.

