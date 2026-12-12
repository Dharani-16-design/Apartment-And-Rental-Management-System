# Apartment and Rental Management System (Maven)

Java 21, Servlets/JSP (Jakarta EE 10), Apache Tomcat 10.1, Gson. Data is saved to `apartment_data.json` in your user folder.

## Open in Eclipse
1. File > Import > Maven > Existing Maven Projects > Browse to this folder > Finish.
2. Wait for Maven to download dependencies (internet needed the first time).
3. Right-click the project > Properties > Targeted Runtimes > tick Apache Tomcat v10.1 > Apply.
4. Right-click the project > Run As > Run on Server > Tomcat v10.1.
5. Open http://localhost:8080/ApartmentAndRentalManagementSystem/

## Build a WAR
    mvn clean package
The file is created at target/ApartmentAndRentalManagementSystem.war. Copy it into Tomcat's webapps folder.
