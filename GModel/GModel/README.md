# GModel — gunshot vs background (binary CNN)

Trains a **log-mel spectrogram + CNN** in TensorFlow/Keras. The model’s **first layer is the mel transform**, so **SavedModel and `.keras` exports include the same preprocessing** as training—match this in a React app or reimplement from `preprocessing_config.json`.

## Setup

```bash
cd GModel
pip install -r requirements.txt
```

Audio is expected at **16 kHz** mono (your dataset was resampled already). See `training/config.py` for window length and mel parameters.

## Train

From the repo root:

```bash
python -m training.train --epochs 80 --batch-size 32 --export-dir exports/gunshot_cnn
```

Outputs under `--export-dir`:

| Path | Purpose |
|------|---------|
| `saved_model/` | TensorFlow **SavedModel** (Python, TF Serving, some converters) |
| `model_final.keras` | Full Keras model for Python inference |
| `checkpoints/best.keras` | Best validation **AUC** |
| `preprocessing_config.json` | Sample rate, STFT/mel settings for clients |
| `data_split.json` | Train/val file lists |

## Inference (Python)

```bash
python -m training.infer path/to/audio.wav --model exports/gunshot_cnn/model_final.keras
```

## Production worker (Supabase + auto status)

The **`inference_service/`** FastAPI app downloads audio from a `device_events` row, runs the same model, updates `gunshot_probability` / `sound_high`, and **can set `status` + `resolved_at`** automatically. See **`inference_service/README.md`**.

## TensorFlow.js (React)

1. Install the converter: `pip install tensorflowjs`
2. Convert the Keras export:

```bash
tensorflowjs_converter --input_format=keras exports/gunshot_cnn/model_final.keras exports/gunshot_cnn/tfjs_model
```

3. In the browser, run the same **waveform shape** (`target_samples` in `preprocessing_config.json`), **float32** in **[-1, 1]**, then feed `model.predict`. The graph already contains the log-mel layer, so **do not** compute mel separately unless you use a weights-only export.

## Notes

- Classes are **imbalanced** (more background than gunshot). Training uses **class weights**; tune the decision threshold on validation data for your deployment (safety vs false alarms).
