@echo off
setlocal enabledelayedexpansion
rem Build peiwan.war from src/ + WebContent/ (dynamic web project, no pom.xml)
rem Requires: %CATALINA_HOME% pointing to Tomcat 9.0.x, javac/jar on PATH

set "PROJECT_DIR=%~dp0"
set "WEB=%PROJECT_DIR%WebContent"
set "CLASSES=%WEB%\WEB-INF\classes"
set "LIB=%WEB%\WEB-INF\lib"
set "WAR=%PROJECT_DIR%peiwan.war"

if "%CATALINA_HOME%"=="" if not "%TOMCAT_HOME%"=="" set "CATALINA_HOME=%TOMCAT_HOME%"
if "%CATALINA_HOME%"=="" (
  echo [ERROR] CATALINA_HOME is not set. Set it to your Tomcat 9.0.x directory and retry.
  exit /b 1
)
set "SERVLET_JAR=%CATALINA_HOME%\lib\servlet-api.jar"
if not exist "%SERVLET_JAR%" (
  echo [ERROR] servlet-api.jar not found: %SERVLET_JAR%
  exit /b 1
)

set "JAVAC=javac"
set "JAR=jar"
if defined JAVA_HOME if exist "%JAVA_HOME%\bin\javac.exe" set "JAVAC=%JAVA_HOME%\bin\javac.exe"
if defined JAVA_HOME if exist "%JAVA_HOME%\bin\jar.exe" set "JAR=%JAVA_HOME%\bin\jar.exe"
set "CP=%SERVLET_JAR%"
for %%j in ("%LIB%\*.jar") do set "CP=!CP!;%%~fj"

if not exist "%CLASSES%" mkdir "%CLASSES%"

set "SRCLIST=%TEMP%\peiwan-sources.txt"
if exist "%SRCLIST%" del /q "%SRCLIST%"
for /r "%PROJECT_DIR%src" %%f in (*.java) do (
  set "F=%%~ff"
  echo !F:\=/!>> "%SRCLIST%"
)

echo [1/2] compiling sources ...
"%JAVAC%" -encoding UTF-8 -source 8 -target 8 -cp "!CP!" -d "%CLASSES%" @"%SRCLIST%"
if errorlevel 1 (
  echo [ERROR] javac failed.
  exit /b 1
)

echo [2/2] packaging war ...
if exist "%WAR%" del /q "%WAR%"
"%JAR%" -cf "%WAR%" -C "%WEB%" .
if errorlevel 1 (
  echo [ERROR] jar failed.
  exit /b 1
)

for %%f in ("%WAR%") do echo [OK] %%~nxf  %%~zf bytes
echo Next: copy %WAR% to %CATALINA_HOME%\webapps\ and run startup.bat
endlocal
