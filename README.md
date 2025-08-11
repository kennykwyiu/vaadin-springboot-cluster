# Vaadin 24 + Spring Boot 3.4.5 Cluster Application

A production-ready Vaadin 24 application built with Spring Boot 3.4.5, configured for external Tomcat deployment with clustering, session sharing, and Apache HTTP Server integration using AJP 1.3 connector.

## Features

- **Vaadin 24**: Modern web application framework with rich UI components
- **Spring Boot 3.4.5**: Enterprise-grade application framework with auto-configuration
- **External Tomcat Deployment**: WAR packaging for external Tomcat servers
- **Session Clustering**: Native Tomcat clustering with DeltaManager for session replication
- **Load Balancing**: Apache HTTP Server with AJP 1.3 connector for optimal performance
- **High Availability**: Failover support with session persistence across cluster members
- **Production Ready**: Security hardening, monitoring, and performance optimizations

## Quick Start

### Prerequisites

- Java 17 or later
- Maven 3.6.3 or later
- Apache Tomcat 10.1.x
- Apache HTTP Server 2.4.x

### Build the Application

```bash
# Development build
mvn clean package

# Production build
mvn clean package -Pproduction
```

### Deploy to Tomcat

1. Copy the generated WAR file to Tomcat webapps directory:
   ```bash
   cp target/vaadin-springboot-cluster-1.0.0.war $CATALINA_HOME/webapps/
   ```

2. Configure Tomcat with the provided configurations:
   - Copy `tomcat-config/server.xml` to `$CATALINA_HOME/conf/`
   - Copy `tomcat-config/setenv.sh` to `$CATALINA_HOME/bin/`
   - Make setenv.sh executable: `chmod +x $CATALINA_HOME/bin/setenv.sh`

3. Start Tomcat:
   ```bash
   $CATALINA_HOME/bin/startup.sh
   ```

4. Access the application at: `http://localhost:8080/vaadin-springboot-cluster-1.0.0/`

## Project Structure

```
vaadin-springboot-cluster/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/example/vaadinapp/
│   │   │       ├── VaadinClusterApplication.java
│   │   │       └── views/
│   │   │           └── MainView.java
│   │   ├── resources/
│   │   │   └── application.properties
│   │   └── webapp/
│   │       ├── META-INF/
│   │       │   └── context.xml
│   │       └── WEB-INF/
│   │           └── web.xml
├── tomcat-config/
│   ├── server.xml              # Primary Tomcat configuration
│   ├── server-node2.xml        # Secondary node configuration
│   ├── context.xml             # Global context configuration
│   ├── setenv.sh               # Environment script for node 1
│   └── setenv-node2.sh         # Environment script for node 2
├── apache-config/
│   └── vaadin-cluster.conf     # Apache virtual host configuration
├── pom.xml                     # Maven project configuration
├── DEPLOYMENT_GUIDE.md         # Comprehensive deployment guide
└── README.md                   # This file
```

## Configuration Files

### Key Configuration Files

- **pom.xml**: Maven dependencies and build configuration
- **application.properties**: Spring Boot application configuration
- **web.xml**: Servlet container configuration with clustering support
- **context.xml**: Session manager configuration for clustering
- **server.xml**: Tomcat server configuration with AJP and clustering
- **setenv.sh**: JVM and environment configuration for Tomcat

### Clustering Configuration

The application uses Tomcat's native clustering capabilities:

- **Session Replication**: DeltaManager replicates sessions across all cluster members
- **Member Discovery**: Multicast-based discovery (configurable to TCP)
- **Load Balancing**: Apache HTTP Server with sticky sessions
- **Failover**: Automatic failover with session preservation

## Deployment Options

### Single Instance (Development)

For development and testing:

1. Build the application: `mvn clean package`
2. Deploy to single Tomcat instance
3. Access directly via HTTP connector

### Clustered Deployment (Production)

For production environments:

1. Set up multiple Tomcat instances with unique configurations
2. Configure Apache HTTP Server with AJP load balancing
3. Deploy application to all cluster members
4. Test session replication and failover

## Documentation

- **[DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)**: Comprehensive deployment and configuration guide
- **[Apache Configuration](apache-config/)**: Apache HTTP Server configuration files
- **[Tomcat Configuration](tomcat-config/)**: Tomcat server configuration files

## Testing the Cluster

The application includes a test interface to verify clustering functionality:

1. Access the application through Apache HTTP Server
2. Use the "Test Session Clustering" button to create session data
3. Note the current server instance displayed
4. Stop the current Tomcat instance
5. Refresh the page - session should persist on another instance

## Monitoring

### Health Endpoints

The application exposes Spring Boot Actuator endpoints:

- `/actuator/health`: Application health status
- `/actuator/info`: Application information
- `/actuator/sessions`: Session information (if configured)

### Log Files

Monitor the following log files:

- **Tomcat**: `$CATALINA_HOME/logs/catalina.out`
- **Application**: `$CATALINA_HOME/logs/vaadin-cluster.log`
- **Apache**: `/var/log/apache2/vaadin-cluster-access.log`
- **Cluster**: Filter catalina.out for "cluster", "member", "session"

### Balancer Manager

Access the Apache balancer manager at: `http://your-server/balancer-manager`

## Security Considerations

### Production Deployment

For production environments:

1. **Enable HTTPS**: Configure SSL certificates in Apache
2. **Secure AJP**: Use shared secrets between Apache and Tomcat
3. **Firewall Rules**: Restrict access to cluster communication ports
4. **Remove Debug Features**: Disable balancer manager and debug logging
5. **Update Dependencies**: Keep all components updated with security patches

### Network Security

- Bind AJP connectors to localhost or private networks
- Use firewall rules to restrict cluster communication
- Implement network segmentation for cluster traffic

## Troubleshooting

### Common Issues

1. **Session Replication Not Working**
   - Check cluster membership in logs
   - Verify multicast connectivity
   - Ensure unique jvmRoute values

2. **AJP Connection Failures**
   - Test AJP port connectivity
   - Verify Apache mod_proxy_ajp is enabled
   - Check firewall rules

3. **High Memory Usage**
   - Monitor JVM memory with jstat
   - Adjust heap sizes in setenv.sh
   - Implement session timeout policies

See the [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) for detailed troubleshooting information.

## Support

For issues and questions:

1. Check the comprehensive [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)
2. Review Tomcat and Apache documentation
3. Monitor application and cluster logs
4. Use the provided diagnostic scripts

## License

This project is provided as-is for educational and development purposes.

