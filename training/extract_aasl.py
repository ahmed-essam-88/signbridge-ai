import os, sys, csv, time, glob
os.environ['TF_CPP_MIN_LOG_LEVEL']='3'
import numpy as np
from PIL import Image as PILImage
import mediapipe as mp
from mediapipe.tasks import python as mp_python
from mediapipe.tasks.python import vision

ROOT='/tmp/arsl/images'
OUT='/tmp/arsl/landmarks_aasl'
MODEL='/tmp/arsl/models/hand_landmarker.task'
os.makedirs(OUT, exist_ok=True)
CLASSES_PER_CALL=int(sys.argv[1]) if len(sys.argv)>1 else 4

options = vision.HandLandmarkerOptions(
    base_options=mp_python.BaseOptions(model_asset_path=MODEL), num_hands=1,
    min_hand_detection_confidence=0.25, running_mode=vision.RunningMode.IMAGE)
landmarker = vision.HandLandmarker.create_from_options(options)

def normalize(lm):
    pts = np.array([[l.x, l.y, l.z] for l in lm], dtype=np.float32)
    pts = pts - pts[0]
    scale = np.linalg.norm(pts[12])
    if scale > 1e-6: pts = pts / scale
    return pts.flatten()

done = 0
for cls in sorted(os.listdir(ROOT)):
    out_csv = os.path.join(OUT, cls + '.csv')
    if os.path.exists(out_csv + '.done'): continue
    if done >= CLASSES_PER_CALL:
        print('CALL_LIMIT'); break
    files = sorted(glob.glob(os.path.join(ROOT, cls, '*')))
    n_ok = n_fail = 0
    t0 = time.time()
    with open(out_csv, 'w', newline='') as f:
        w = csv.writer(f)
        for fp in files:
            try:
                pil = PILImage.open(fp).convert('RGB')
                if max(pil.size) > 768: pil.thumbnail((768,768))
                res = landmarker.detect(mp.Image(image_format=mp.ImageFormat.SRGB, data=np.asarray(pil)))
                if res.hand_landmarks:
                    w.writerow([cls] + normalize(res.hand_landmarks[0]).tolist()); n_ok += 1
                else: n_fail += 1
            except Exception:
                n_fail += 1
    open(out_csv + '.done','w').write(f'ok={n_ok} fail={n_fail}')
    done += 1
    print(f'{cls}: ok={n_ok} fail={n_fail} ({time.time()-t0:.1f}s)', flush=True)
