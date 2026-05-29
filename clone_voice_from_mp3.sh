#!/bin/bash

# Script to convert MP3 to WAV and clone voice using pocket-tts

if [ $# -lt 3 ]; then
    echo "Usage: $0 <input.mp3> <text_to_say> <output.wav>"
    echo "Example: $0 voice.mp3 \"Hello world\" output.wav"
    exit 1
fi

INPUT_MP3="$1"
TEXT="$2"
OUTPUT_WAV="$3"
TEMP_WAV="temp_voice_$(date +%s).wav"

# Check if input file exists
if [ ! -f "$INPUT_MP3" ]; then
    echo "Error: Input file '$INPUT_MP3' not found!"
    exit 1
fi

# Check if ffmpeg is available
if ! command -v ffmpeg &> /dev/null; then
    echo "Error: ffmpeg is required but not installed."
    echo "Install it with: brew install ffmpeg"
    exit 1
fi

echo "Converting MP3 to WAV..."
ffmpeg -i "$INPUT_MP3" -ar 24000 -ac 1 -f wav "$TEMP_WAV" -y -loglevel error

if [ $? -ne 0 ]; then
    echo "Error: Failed to convert MP3 to WAV"
    exit 1
fi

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
