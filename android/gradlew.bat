@rem
@rem Gradle wrapper script for Architect Planner (Windows)
@rem

@if "%DEBUG%"=="" @echo off
@rem ##########################################################################
@rem
@rem  Gradle startup script for Windows
@rem
@rem ##########################################################################

@rem Set local scope for the variables with windows NT shell
if "%OS%"=="Windows_NT" setlocal

set DIRNAME=%~dp0
if "%DIRNAME%"=="" set DIRNAME=.
set APP_BASE_NAME=%~n0
set APP_HOME=%DIRNAME%

@rem Resolve any "." and ".." in APP_HOME to make it shorter.
for %%i in ("%APP_HOME%") do set APP_HOME=%%~fi

@rem Add default JVM options here. You can also use JAVA_OPTS and GRADLE_OPTS to pass JVM options to this script.
set DEFAULT_JVM_OPTS=

@rem Find java.exe
if defined JAVA_HOME goto findJavaFromJavaHome

set JAVA_EXE=java.exe
%JAVA_EXE% -version >NUL 2>&1
if "%ERRORLEVEL%"=="0" goto init

echo.
echo ERROR: JAVA_HOME is not set and no 'java' command could be found in your PATH.
echo.
exit /b 1

:findJavaFromJavaHome
set JAVA_HOME=%JAVA_HOME:"=%
set JAVA_EXE=%JAVA_HOME%/bin/java.exe

if exist "%JAVA_EXE%" goto init

echo.
echo ERROR: JAVA_HOME is set to an invalid directory: %JAVA_HOME%
echo.
exit /b 1

:init
@rem Get command-line arguments, handling Windows variants

if not "%OS%"=="Windows_NT" goto win9xME_args

:win9xME_args
@rem Slurp the command line arguments.
set CMD_LINE_ARGS=
:set
set cmd_line_args=%cmd_line_args% %1
shift
if not "%~1"=="" goto set

:win9xME_args_end

set CMD_LINE_ARGS=%cmd_line_args%

:init_end

@rem Bootstrap wrapper jar if missing
set WRAPPER_JAR=%APP_HOME%\gradle\wrapper\gradle-wrapper.jar
set WRAPPER_PROPERTIES=%APP_HOME%\gradle\wrapper\gradle-wrapper.properties

if not exist "%WRAPPER_JAR%" (
    echo Downloading Gradle Wrapper...
    for /f "usebackq tokens=1* delims==" %%a in ("%WRAPPER_PROPERTIES%") do (
        if "%%a"=="distributionUrl" set DISTRIBUTION_URL=%%b
    )
    if not defined DISTRIBUTION_URL (
        echo Could not find distributionUrl in %WRAPPER_PROPERTIES%
        exit /b 1
    )
    powershell -Command "Invoke-WebRequest -Uri '%DISTRIBUTION_URL%' -OutFile '%TEMP%\gradle-wrapper.zip'"
    powershell -Command "Expand-Archive -Path '%TEMP%\gradle-wrapper.zip' -DestinationPath '%TEMP%\gradle-extract' -Force"
    for /d %%d in ("%TEMP%\gradle-extract\*") do (
        copy "%%d\lib\gradle-wrapper.jar" "%WRAPPER_JAR%" 2>nul
    )
)

@rem Execute Gradle
"%JAVA_EXE%" %DEFAULT_JVM_OPTS% -classpath "%WRAPPER_JAR%" org.gradle.wrapper.GradleWrapperMain %CMD_LINE_ARGS%
