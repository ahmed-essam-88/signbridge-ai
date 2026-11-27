# Dataset

## AASL — RGB Arabic Alphabets Sign Language Dataset (used)

- 7,857 raw RGB images, 31 Arabic alphabet signs, 200+ participants, varied lighting/backgrounds.
- License: **CC BY-SA 4.0** (attribution + share-alike). Source: https://huggingface.co/datasets/pain/AASL
- Paper: Al-Barham et al., arXiv:2301.11932.
- Landmarks extracted with Google MediaPipe Hand Landmarker (float16 task model). 7,510 of ~7,857 images yielded a confident hand detection (detection failure rate ~4.4%, recorded per class).
- The 31 reference photos shipped in `assets/signs/` are samples from this dataset (CC BY-SA 4.0); attribution is shown in-app (sign detail + about screens).

## ArSL2018 / ArASL 54K (tried, rejected)

- 54,049 images, 32 classes, CC BY 4.0, Mendeley Data (doi:10.17632/y7pckrw6z2.1).
- Rejected because its images are preprocessed 64x64 grayscale crops: MediaPipe's palm detector found no hand in them (0% detection in testing), so they cannot feed the landmark-based pipeline the app uses at runtime.
