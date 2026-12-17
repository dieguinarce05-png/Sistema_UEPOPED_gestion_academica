@echo off
REM ============================================================
REM  Detiene Tomcat (Sistema UEP OPED).
REM ============================================================
set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-17.0.17.10-hotspot"
set "CATALINA_HOME=C:\apache-tomcat-10.1.60"
echo Deteniendo Tomcat...
call "%CATALINA_HOME%\bin\shutdown.bat"
echo Listo.
pause
