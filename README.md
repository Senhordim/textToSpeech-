# audio-tts

Text-to-speech generation using [OmniVoice](https://huggingface.co/k2-fsa/OmniVoice) with voice cloning from a reference audio file.

## Requirements

- Python 3.13+
- [uv](https://github.com/astral-sh/uv)
- ffmpeg (`brew install ffmpeg`)
- HuggingFace token (for downloading model weights)

## Setup

```bash
# Install dependencies
uv sync

# Set HuggingFace token
export HF_TOKEN=hf_your_token_here
```

## Usage

### Generate audio

1. Place a reference WAV file named `ref.wav` in the project root (10–15s, 24kHz mono recommended)
2. Edit the `text` and `ref_text` fields in `main.py`
3. Run:

```bash
uv run main.py
```

Output saved as `out.wav` (24kHz mono WAV).

### Convert WAV → MP3

```bash
./wav_to_mp3.sh out.wav
```

Options:

| Flag | Description | Default |
|------|-------------|---------|
| `-b BITRATE` | MP3 bitrate (e.g. `128k`, `320k`) | `192k` |
| `-o PASTA` | Output directory | same as input |
| `-r` | Recursive search in subdirectories | off |
| `-d` | Delete original WAV after conversion | off |

```bash
# Examples
./wav_to_mp3.sh -b 320k out.wav
./wav_to_mp3.sh -o ./mp3s -r ./audio/
./wav_to_mp3.sh *.wav
```

## Reference audio (`ref.wav`)

OmniVoice clones voice characteristics from `ref.wav`. Quality tips:

- Clear recording, no background noise
- 10–20 seconds of natural speech
- Match tone/style described in `ref_text`
- Convert existing audio: `ffmpeg -i input.mp3 -ar 24000 -ac 1 ref.wav`

## Device configuration

Edit `main.py` line 6 to match your hardware:

```python
# Apple Silicon (MPS)
model = OmniVoice.from_pretrained("k2-fsa/OmniVoice", device_map="mps", dtype=torch.float32)

# NVIDIA GPU
model = OmniVoice.from_pretrained("k2-fsa/OmniVoice", device_map="cuda:0", dtype=torch.float16)

# CPU
model = OmniVoice.from_pretrained("k2-fsa/OmniVoice", device_map="cpu", dtype=torch.float32)
```
