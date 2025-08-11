package com.example.vaadinapp.views;

import com.vaadin.flow.component.button.Button;
import com.vaadin.flow.component.html.H1;
import com.vaadin.flow.component.html.Paragraph;
import com.vaadin.flow.component.notification.Notification;
import com.vaadin.flow.component.orderedlayout.VerticalLayout;
import com.vaadin.flow.component.textfield.TextField;
import com.vaadin.flow.router.Route;
import com.vaadin.flow.server.VaadinSession;
import org.springframework.beans.factory.annotation.Value;

/**
 * Main view of the Vaadin application demonstrating session clustering.
 */
@Route("")
public class MainView extends VerticalLayout {

    @Value("${server.port:8080}")
    private String serverPort;

    public MainView() {
        createUI();
    }

    private void createUI() {
        // Header
        H1 title = new H1("Vaadin 24 + Spring Boot 3.4.5 Cluster Demo");
        
        // Session info
        String sessionId = VaadinSession.getCurrent().getSession().getId();
        Paragraph sessionInfo = new Paragraph("Session ID: " + sessionId);
        
        // Server info
        Paragraph serverInfo = new Paragraph("Server Instance: " + 
            System.getProperty("server.instance", "Unknown"));
        
        // Interactive components
        TextField nameField = new TextField("Enter your name");
        nameField.setPlaceholder("Your name here...");
        
        Button greetButton = new Button("Greet", event -> {
            String name = nameField.getValue();
            if (name.trim().isEmpty()) {
                Notification.show("Please enter your name!");
            } else {
                // Store in session to test clustering
                VaadinSession.getCurrent().getSession().setAttribute("userName", name);
                Notification.show("Hello " + name + "! Your name is stored in the session.");
            }
        });
        
        Button showStoredNameButton = new Button("Show Stored Name", event -> {
            String storedName = (String) VaadinSession.getCurrent().getSession().getAttribute("userName");
            if (storedName != null) {
                Notification.show("Stored name: " + storedName);
            } else {
                Notification.show("No name stored in session yet.");
            }
        });
        
        Button sessionTestButton = new Button("Test Session Clustering", event -> {
            // Increment counter in session
            Integer counter = (Integer) VaadinSession.getCurrent().getSession().getAttribute("counter");
            if (counter == null) {
                counter = 0;
            }
            counter++;
            VaadinSession.getCurrent().getSession().setAttribute("counter", counter);
            Notification.show("Counter: " + counter + " (stored in clustered session)");
        });
        
        // Layout
        setMargin(true);
        setSpacing(true);
        setAlignItems(Alignment.CENTER);
        
        add(title, sessionInfo, serverInfo, nameField, greetButton, 
            showStoredNameButton, sessionTestButton);
        
        // Style
        setWidth("100%");
        setMaxWidth("600px");
        getStyle().set("margin", "0 auto");
    }
}

