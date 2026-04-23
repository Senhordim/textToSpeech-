import os
from dotenv import load_dotenv

from omnivoice import OmniVoice
import soundfile as sf
import torch

load_dotenv()

HF_TOKEN = os.getenv("HF_TOKEN")

model = OmniVoice.from_pretrained(
    "k2-fsa/OmniVoice", device_map="mps", dtype=torch.float32
)


def main():
    # Generate audio
    audio = model.generate(
        text="""
            Startamus.
            Tecnologia que gera resultado de verdade.

            Ajudamos empresas a evoluir com software sob medida e inteligência artificial aplicada ao negócio — sem complicação, sem promessas vazias.

            Mais eficiência, menos retrabalho.
            Mais crescimento, com direção.

            Startamus.
            Transformando ideias em soluções que funcionam.
        """,
        language="pt",
        instruct="""
            female, low pitch, british accent,
        """,
        ref_text="Transcription of the reference audio.",
    )  # audio is a list of `np.ndarray` with shape (T,) at 24 kHz.

    sf.write("out.wav", audio[0], 24000)


if __name__ == "__main__":
    main()


# Load the model
