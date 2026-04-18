@echo off
echo ============================================
echo  AuraWell Backend — Spring Boot 3.2
echo ============================================
echo.
echo Starting server on http://localhost:8080
echo Make sure MySQL is running before this!
echo.
cd /d "%~dp0"
mvn spring-boot:run
pause
