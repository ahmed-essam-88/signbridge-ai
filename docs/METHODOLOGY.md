# Methodology

## Pipeline (training and runtime are identical)

1. Camera frame / dataset image
2. MediaPipe Hand Landmarker -> 21 landmarks x (x, y, z)
3. Normalization: subtract wrist (landmark 0), scale by ||landmark 12 - wrist|| (position- and scale-invariant)
4. MLP classifier 63 -> 128 (ReLU, dropout 0.3) -> 64 (ReLU, dropout 0.2) -> 31 (softmax)
5. Confidence threshold 0.55; below it the app shows "Low confidence", never a guessed letter
6. Temporal smoothing: majority vote over an 8-frame window (>=5 votes) before a letter is added to the sentence

## Data split

- 7,510 landmark samples, 31 classes
- train/val/test = 70/15/15, stratified random, seed 42
- Limitation: the AASL dataset does not include signer IDs, so a signer-independent split was not possible. Random splitting can overestimate real-world generalization; this is disclosed in-app and here.

## Measured results (this exact model, not claimed targets)

See `assets/data/metrics.json` (also shown in the app's Research screen):

- Test accuracy: **96.1%** (Keras and exported TFLite identical)
- Macro precision 0.961 / recall 0.958 / F1 0.959
- Confusion matrix: `training/confusion_matrix.png`
- Inference: ~40 ms/sample on a 1-core sandbox CPU (phones with NNAPI/GPU delegates will differ; not measured on-device)

## Reproduce

```bash
pip install tensorflow-cpu mediapipe scikit-learn matplotlib pillow
# download AASL images.zip from HuggingFace, extract to training/images/
python training/extract_aasl.py   # landmark CSVs per class
python training/train.py          # trains, evaluates, exports TFLite + metrics
```
