import os, csv, glob, json, time
os.environ['TF_CPP_MIN_LOG_LEVEL']='3'
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, precision_recall_fscore_support, confusion_matrix
import tensorflow as tf

DIR='/tmp/arsl/landmarks_aasl'
AR = {'Alef':'أ','Beh':'ب','Teh':'ت','Theh':'ث','Jeem':'ج','Hah':'ح','Khah':'خ','Dal':'د','thal':'ذ','Reh':'ر','Zain':'ز','Seen':'س','Sheen':'ش','Sad':'ص','Dad':'ض','Tah':'ط','Zah':'ظ','Ain':'ع','Ghain':'غ','Feh':'ف','Qaf':'ق','Kaf':'ك','Lam':'ل','Meem':'م','Noon':'ن','Heh':'ه','Waw':'و','Yeh':'ي','Teh_Marbuta':'ة','Al':'ال','Laa':'لا','Ain2':None}
X, y = [], []
per_class_counts = {}
for fp in sorted(glob.glob(os.path.join(DIR,'*.csv'))):
    cls = os.path.basename(fp)[:-4]
    rows = list(csv.reader(open(fp)))
    per_class_counts[cls] = len(rows)
    for r in rows:
        X.append([float(v) for v in r[1:]]); y.append(cls)
X = np.array(X, dtype=np.float32); y = np.array(y)
classes = sorted(set(y))
print('classes:', len(classes), 'samples:', len(X))
cls_to_idx = {c:i for i,c in enumerate(classes)}
yi = np.array([cls_to_idx[c] for c in y])

X_tr, X_tmp, y_tr, y_tmp = train_test_split(X, yi, test_size=0.30, stratify=yi, random_state=42)
X_val, X_te, y_val, y_te = train_test_split(X_tmp, y_tmp, test_size=0.50, stratify=y_tmp, random_state=42)
print('train/val/test:', len(X_tr), len(X_val), len(X_te))

model = tf.keras.Sequential([
    tf.keras.layers.Input(shape=(63,)),
    tf.keras.layers.Dense(128, activation='relu'),
    tf.keras.layers.Dropout(0.3),
    tf.keras.layers.Dense(64, activation='relu'),
    tf.keras.layers.Dropout(0.2),
    tf.keras.layers.Dense(len(classes), activation='softmax'),
])
model.compile(optimizer='adam', loss='sparse_categorical_crossentropy', metrics=['accuracy'])
cb = [tf.keras.callbacks.EarlyStopping(monitor='val_loss', patience=8, restore_best_weights=True)]
t0=time.time()
hist = model.fit(X_tr, y_tr, validation_data=(X_val, y_val), epochs=60, batch_size=32, callbacks=cb, verbose=0)
train_time = time.time()-t0

y_pred = model.predict(X_te, verbose=0).argmax(axis=1)
acc = accuracy_score(y_te, y_pred)
prec, rec, f1, _ = precision_recall_fscore_support(y_te, y_pred, average='macro')
cm = confusion_matrix(y_te, y_pred).tolist()

# inference time benchmark (single sample, CPU)
import statistics
for _ in range(20): model.predict(X_te[:1], verbose=0)
ts=[]
for _ in range(100):
    t=time.perf_counter(); model.predict(X_te[:1], verbose=0); ts.append((time.perf_counter()-t)*1000)
inf_ms = statistics.median(ts)

# per-class accuracy on test
per_class = {}
for i,c in enumerate(classes):
    mask = y_te==i
    per_class[c] = float(accuracy_score(y_te[mask], y_pred[mask])) if mask.sum() else None

model.export('/tmp/arsl/saved_model')
converter = tf.lite.TFLiteConverter.from_saved_model('/tmp/arsl/saved_model')
tfl = converter.convert()
open('/tmp/arsl/arsl_classifier.tflite','wb').write(tfl)
# verify tflite accuracy
interp = tf.lite.Interpreter(model_path='/tmp/arsl/arsl_classifier.tflite')
interp.allocate_tensors()
inp = interp.get_input_details()[0]; outp = interp.get_output_details()[0]
ok=0
for i in range(len(X_te)):
    interp.set_tensor(inp['index'], X_te[i:i+1])
    interp.invoke()
    if interp.get_tensor(outp['index']).argmax()==y_te[i]: ok+=1
tfl_acc = ok/len(X_te)

labels = [{'key':c, 'arabic':AR.get(c,c), 'index':cls_to_idx[c]} for c in classes]
json.dump(labels, open('/tmp/arsl/labels.json','w'), ensure_ascii=False, indent=1)

metrics = {
 'dataset':'AASL (RGB Arabic Alphabets Sign Language), 31 classes',
 'license':'CC BY-SA 4.0',
 'samples_total': int(len(X)),
 'per_class_samples': per_class_counts,
 'split': {'train': int(len(X_tr)), 'val': int(len(X_val)), 'test': int(len(X_te)), 'method':'stratified random 70/15/15; signer info not available in dataset, documented limitation'},
 'keras_test_accuracy': float(acc),
 'tflite_test_accuracy': float(tfl_acc),
 'precision_macro': float(prec), 'recall_macro': float(rec), 'f1_macro': float(f1),
 'train_seconds': round(train_time,1),
 'inference_ms_single_sample_cpu': round(inf_ms,2),
 'epochs_run': len(hist.history['loss']),
 'final_val_accuracy': float(hist.history['val_accuracy'][-1]),
 'per_class_test_accuracy': per_class,
 'confusion_matrix': cm,
}
json.dump(metrics, open('/tmp/arsl/metrics.json','w'), ensure_ascii=False, indent=1)
print(json.dumps({k:v for k,v in metrics.items() if k not in ('confusion_matrix','per_class_test_accuracy','per_class_samples')}, indent=1))

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
fig, ax = plt.subplots(figsize=(12,10))
ax.imshow(np.array(cm), cmap='Blues')
ax.set_xticks(range(len(classes))); ax.set_yticks(range(len(classes)))
ax.set_xticklabels(classes, rotation=90, fontsize=7); ax.set_yticklabels(classes, fontsize=7)
ax.set_title('AASL landmark classifier - test confusion matrix')
plt.tight_layout(); plt.savefig('/tmp/arsl/confusion_matrix.png', dpi=110)
print('saved confusion_matrix.png')
