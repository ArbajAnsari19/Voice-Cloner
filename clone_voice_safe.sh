#!/bin/bash

# Script to safely clone voice from MP3 or WAV files
# Handles audio truncation and format conversion

if [ $# -lt 3 ]; then
    echo "Usage: $0 <input.mp3 or input.wav> <text_to_say> <output.wav>"
    echo "Example: $0 voice.mp3 \"Hello world\" output.wav"
    exit 1
fi

INPUT_FILE="$1"
TEXT="$2"
OUTPUT_WAV="$3"
TEMP_WAV="temp_voice_$(date +%s).wav"

# Check if input file exists
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: Input file '$INPUT_FILE' not found!"
    exit 1
fi

# Check if ffmpeg is available
if ! command -v ffmpeg &> /dev/null; then
    echo "Error: ffmpeg is required but not installed."
    echo "Install it with: brew install ffmpeg"
    exit 1
fi

# Get file extension
INPUT_EXT="${INPUT_FILE##*.}"

echo "Processing audio file: $INPUT_FILE"

# Convert and truncate audio to safe format (24kHz, mono, max 30 seconds)
if [ "$INPUT_EXT" = "mp3" ] || [ "$INPUT_EXT" = "MP3" ]; then
    echo "Converting MP3 to WAV (truncated to 30 seconds)..."
    ffmpeg -i "$INPUT_FILE" -ar 24000 -ac 1 -f wav -t 30 "$TEMP_WAV" -y -loglevel error
elif [ "$INPUT_EXT" = "wav" ] || [ "$INPUT_EXT" = "WAV" ]; then
    echo "Processing WAV file (truncated to 30 seconds)..."
    ffmpeg -i "$INPUT_FILE" -ar 24000 -ac 1 -f wav -t 30 "$TEMP_WAV" -y -loglevel error
else
    echo "Converting audio file (truncated to 30 seconds)..."
    ffmpeg -i "$INPUT_FILE" -ar 24000 -ac 1 -f wav -t 30 "$TEMP_WAV" -y -loglevel error
fi

if [ $? -ne 0 ]; then
    echo "Error: Failed to process audio file"
    exit 1
fi

# Check if temp file was created
if [ ! -f "$TEMP_WAV" ]; then
    echo "Error: Failed to create processed audio file"
    exit 1
fi

# Get audio duration to verify
DURATION=$(ffprobe -v error -show_entries stream=duration -of default=noprint_wrappers=1:nokey=1 "$TEMP_WAV" 2>/dev/null | head -1)
echo "Processed audio duration: ${DURATION}s"

echo "Cloning voice with pocket-tts..."
uvx pocket-tts generate --text "$TEXT" --voice "$TEMP_WAV" --output-path "$OUTPUT_WAV"

# Clean up temp file
rm -f "$TEMP_WAV"

if [ -f "$OUTPUT_WAV" ]; then
    echo "✅ Success! Output saved to: $OUTPUT_WAV"
else
    echo "❌ Error: Voice cloning failed"
    exit 1
fi
