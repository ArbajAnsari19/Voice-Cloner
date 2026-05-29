#!/usr/bin/env python3
"""
Safe voice cloning script that handles audio truncation and format conversion.
Works with MP3, WAV, and other audio formats.
"""

import sys
import subprocess
import tempfile
from pathlib import Path

def check_dependencies():
    """Check if required dependencies are available."""
    try:
        subprocess.run(["ffmpeg", "-version"], capture_output=True, check=True)
    except (subprocess.CalledProcessError, FileNotFoundError):
        print("Error: ffmpeg is required but not installed.")
        print("Install it with: brew install ffmpeg")
        sys.exit(1)

def process_audio(input_file: str, output_file: str, max_duration: int = 30):
    """Convert and truncate audio to WAV format (24kHz, mono, max duration)."""
    cmd = [
        "ffmpeg",
        "-i", input_file,
        "-ar", "24000",  # 24kHz sample rate
        "-ac", "1",      # Mono
        "-f", "wav",
        "-t", str(max_duration),  # Truncate to max duration
        output_file,
        "-y",
        "-loglevel", "error"
    ]
    
    result = subprocess.run(cmd, capture_output=True)
    if result.returncode != 0:
        print(f"Error: Failed to process audio file")
        print(result.stderr.decode())
        sys.exit(1)
    
    return output_file

def clone_voice(input_file: str, text: str, output_file: str):
    """Clone voice using pocket-tts."""
    check_dependencies()
    
    # Process audio file
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as temp_file:
        temp_wav = temp_file.name
    
    try:
        print(f"Processing audio file: {input_file}")
        process_audio(input_file, temp_wav, max_duration=30)
        
        print(f"Cloning voice with pocket-tts...")
        cmd = [
            "uvx", "pocket-tts", "generate",
            "--text", text,
            "--voice", temp_wav,
            "--output-path", output_file
        ]
        
        result = subprocess.run(cmd)
        
        if result.returncode != 0:
            print("❌ Error: Voice cloning failed")
            sys.exit(1)
        
        if Path(output_file).exists():
            print(f"✅ Success! Output saved to: {output_file}")
        else:
            print("❌ Error: Output file was not created")
            sys.exit(1)
            
    finally:
        # Clean up temp file
        Path(temp_wav).unlink(missing_ok=True)

if __name__ == "__main__":
    if len(sys.argv) < 4:
        print("Usage: python clone_voice.py <input.mp3 or input.wav> <text_to_say> <output.wav>")
        print("Example: python clone_voice.py voice.mp3 \"Hello world\" output.wav")
        sys.exit(1)
    
    input_file = sys.argv[1]
    text = sys.argv[2]
    output_file = sys.argv[3]
    
    clone_voice(input_file, text, output_file)
