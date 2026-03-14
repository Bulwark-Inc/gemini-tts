import io
import os
import wave
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
from pydantic import BaseModel
from google import genai
from google.genai import types
from pydub import AudioSegment

# -------------------------
# CONFIG
# -------------------------

PROJECT_ID = "my-portfolio-1756819507950"
LOCATION = "us-central1"

ACCENTS = {
    "English (US)": "US English",
    "English (UK)": "British English",
    "English (India)": "Indian English",
}

VOICES = {
    "Achernar": "Female",
    "Achird": "Male",
    "Algenib": "Male",
    "Algieba": "Male",
    "Alnilam": "Male",
    "Aoede": "Female",
    "Autonoe": "Female",
    "Callirrhoe": "Female",
    "Charon": "Male",
    "Despina": "Female",
    "Enceladus": "Male", 
    "Erinome": "Female",
    "Fenrir": "Male",
    "Gacrux": "Female",
    "Iapetus": "Male",
    "Kore": "Female",
    "Laomedeia": "Female",
    "Leda": "Female",
    "Orus": "Male",
    "Pulcherrima": "Female",
    "Puck": "Male",
    "Rasalgethi": "Male",
    "Sadachbia": "Male",
    "Sadaltager": "Male",
    "Schedar": "Male",
    "Sulafat": "Female",
    "Umbriel": "Male",
    "Vindemiatrix": "Female",
    "Zephyr": "Female",
    "Zubenelgenubi": "Male",
}

# -------------------------
# APP
# -------------------------

app = FastAPI(title="Gemini TTS API")

# -------------------------
# CORS
# -------------------------

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # 🔥 Restrict in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# -------------------------
# REQUEST MODEL
# -------------------------

class TTSRequest(BaseModel):
    content: str
    accent: str
    voice: str
    speed: float = 1.0
    gain: float = 0.0
    style: str


# -------------------------
# ROUTES
# -------------------------

@app.get("/")
def health():
    return {"status": "ok"}


@app.post("/generate")
def generate_tts(request: TTSRequest):

    # Validate request
    if not request.content:
        raise HTTPException(status_code=400, detail="Content is required")

    if request.accent not in ACCENTS:
        raise HTTPException(status_code=400, detail="Invalid accent")

    if request.voice not in VOICES:
        raise HTTPException(status_code=400, detail="Invalid voice")

    try:
        # Initialize client
        client = genai.Client(
            vertexai=True,
            project=PROJECT_ID,
            location=LOCATION,
        )

        instruction = f"""
        Speak using {ACCENTS[request.accent]} accent.
        Speaking speed: {request.speed}x.
        Volume gain: {request.gain} decibels.
        Style: {request.style}.
        """

        full_prompt = instruction + "\n\n" + request.content

        response = client.models.generate_content(
            model="gemini-2.5-pro-tts",
            contents=full_prompt,
            config=types.GenerateContentConfig(
                response_modalities=["AUDIO"],
                speech_config=types.SpeechConfig(
                    voice_config=types.VoiceConfig(
                        prebuilt_voice_config=types.PrebuiltVoiceConfig(
                            voice_name=request.voice
                        )
                    )
                ),
            ),
        )

        raw_bytes = (
            response
            .candidates[0]
            .content.parts[0]
            .inline_data.data
        )

        # Wrap raw PCM into WAV
        wav_buffer = io.BytesIO()
        with wave.open(wav_buffer, "wb") as wf:
            wf.setnchannels(1)
            wf.setsampwidth(2)
            wf.setframerate(24000)
            wf.writeframes(raw_bytes)

        wav_buffer.seek(0)

        # Convert WAV → MP3
        audio = AudioSegment.from_wav(wav_buffer)
        mp3_io = io.BytesIO()
        audio.export(mp3_io, format="mp3")
        mp3_io.seek(0)

        return StreamingResponse(
            mp3_io,
            media_type="audio/mpeg",
            headers={"Content-Disposition": "attachment; filename=tts.mp3"}
        )

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# -------------------------
# LOCAL DEV ENTRYPOINT
# -------------------------

if __name__ == "__main__":
    import uvicorn
    port = int(os.environ.get("PORT", 8080))
    uvicorn.run(app, host="0.0.0.0", port=port)