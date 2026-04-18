# AuraWell Backend

Spring Boot 3.2 + Java 17 + JWT + MySQL

## Prerequisites
- Java 17 installed (`java -version` should show 17)
- Maven installed OR use the `start.bat` file
- MySQL 8 running with `aurawell_db` database created

## How to Run

### Option 1 — Double-click
Double-click `start.bat` in this folder.

### Option 2 — VS Code
1. Open VS Code → File → Open Folder → select this `backend` folder
2. Install "Extension Pack for Java" if prompted
3. Open terminal: `mvn spring-boot:run`

### Option 3 — IntelliJ IDEA
1. Open IntelliJ → Open → select this `backend` folder
2. Wait for Maven to index
3. Run `BackendApplication.java` (green play button)

## Verify It's Working
Open browser → http://localhost:8080/api/auth/health
Should show: `AuraWell Backend is running!`

## API Endpoints
| Method | URL | Auth | Description |
|--------|-----|------|-------------|
| GET | /api/auth/health | None | Health check |
| POST | /api/auth/register | None | Register new user |
| POST | /api/auth/login | None | Login |
| POST | /api/auth/logout | Bearer | Logout |
| GET | /api/auth/me | Bearer | Current user info |

## Database
Make sure you've run `d:\AuraWell Original\database\schema.sql` in MySQL Workbench first.

Connection: `jdbc:mysql://localhost:3306/aurawell_db`  
Username: `root`  
Password: `aurawell123`

## Folder Structure
```
backend/
├── pom.xml                          ← Maven dependencies
├── start.bat                        ← Windows run shortcut
└── src/main/java/com/aurawell/backend/
    ├── BackendApplication.java      ← Entry point
    ├── entity/                      ← Database tables as Java classes
    ├── repository/                  ← Database queries
    ├── dto/                         ← Request/Response data shapes
    ├── security/                    ← JWT filter, UserDetailsService
    ├── config/                      ← Spring Security + CORS
    ├── service/                     ← Business logic
    └── controller/                  ← REST API endpoints
```
