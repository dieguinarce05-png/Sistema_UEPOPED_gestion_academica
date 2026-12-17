@echo off
REM ============================================================
REM  Inicia Tomcat con el Sistema UEP OPED ya desplegado.
REM  Doble clic para arrancar. Luego abri el navegador en:
REM     http://localhost:8080/SistemaUEPOPED/
REM  Para detenerlo: cerra esta ventana o ejecuta DETENER_TOMCAT.bat
REM ============================================================

REM --- Java 17 (el .war fue compilado para Java 17) ---
set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-17.0.17.10-hotspot"

REM --- Tomcat 10.1 autonomo ---
set "CATALINA_HOME=C:\apache-tomcat-10.1.60"

REM --- Conexion a la base academico (MySQL puerto 3306) ---
set "ACADEMICO_DB_URL=jdbc:mysql://localhost:3306/academico"
set "ACADEMICO_DB_USER=root"
set "ACADEMICO_DB_PASSWORD=root123"

echo Iniciando Tomcat... (dejar esta ventana abierta)
echo Abri el navegador en: http://localhost:8080/SistemaUEPOPED/
echo.
call "%CATALINA_HOME%\bin\catalina.bat" run
pause
