@echo off
setlocal ENABLEDELAYEDEXPANSION

REM ============================================
REM  Audio-only MP4 -> YouTube-ready video
REM  Requires: ffmpeg in PATH (choco install ffmpeg-full)
REM ============================================

REM --- User-configurable settings -------------
REM Name of your input MP4 file (audio-only)
set "INPUT=alec1.mp4"

REM Name of the output video file
set "OUTPUT=klingon_anthem.mp4"

REM Resolution for the video
set "RES=1280x720"

REM Text to display in the center of the screen
set "TEXT=Native Klingon speaker Alec Speer singing the Klingon anthem"
REM ============================================

echo.
echo ============================================
echo  Audio-only MP4 -> Video with black background
echo ============================================
echo Input file:  %INPUT%
echo Output file: %OUTPUT%
echo Resolution:  %RES%
echo Text:        %TEXT%
echo.

REM --- Check for ffmpeg -----------------------
where ffmpeg >nul 2>&1
if errorlevel 1 (
    echo [ERROR] ffmpeg was not found in PATH.
    echo Install it with: choco install ffmpeg-full
    echo or add ffmpeg.exe to your PATH.
    echo.
    pause
    exit /b 1
)

REM --- Check for input file -------------------
if not exist "%INPUT%" (
    echo [ERROR] Input file "%INPUT%" not found in:
    cd
    echo.
    echo Make sure this .bat file is in the same folder as %INPUT%.
    echo.
    pause
    exit /b 1
)

REM --- Step 1: Extract audio ------------------
echo [1/3] Extracting audio to audio.m4a ...
ffmpeg -y -i "%INPUT%" -vn -acodec copy audio.m4a
if errorlevel 1 (
    echo [ERROR] Failed to extract audio.
    echo.
    pause
    exit /b 1
)

REM --- Step 2: Create black background --------
echo [2/3] Creating black background image bg.png ...
ffmpeg -y -f lavfi -i color=c=black:s=%RES%:d=60 -frames:v 1 bg.png
if errorlevel 1 (
    echo [ERROR] Failed to create black background image.
    echo.
    pause
    exit /b 1
)

REM --- Step 3: Create final video -------------
echo [3/3] Creating final video "%OUTPUT%" ...

REM Basic version (auto font selection):
ffmpeg -y -loop 1 -i bg.png -i audio.m4a ^
  -vf "drawtext=text='%TEXT%':fontcolor=white:fontsize=40:x=(w-text_w)/2:y=(h-text_h)/2" ^
  -c:v libx264 -tune stillimage -c:a aac -b:a 192k -shortest "%OUTPUT%"

REM If you get a font error, comment the command above and
REM uncomment the one below, adjusting the font file path if needed:
REM ffmpeg -y -loop 1 -i bg.png -i audio.m4a ^
REM   -vf "drawtext=fontfile='C\\:/Windows/Fonts/arial.ttf':text='%TEXT%':fontcolor=white:fontsize=40:x=(w-text_w)/2:y=(h-text_h)/2" ^
REM   -c:v libx264 -tune stillimage -c:a aac -b:a 192k -shortest "%OUTPUT%"

if errorlevel 1 (
    echo [ERROR] Failed to create final video.
    echo.
    pause
    exit /b 1
)

echo.
echo ============================================
echo  Done!
echo  Created "%OUTPUT%" successfully.
echo  You can now upload this file to YouTube / Canva.
echo ============================================
echo.
pause
endlocal
exit /b 0
