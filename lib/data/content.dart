class SignInfo {
  const SignInfo(this.key, this.arabic, this.nameAr, this.nameEn, this.tipAr, this.tipEn);
  final String key;
  final String arabic;
  final String nameAr;
  final String nameEn;
  final String tipAr;
  final String tipEn;
  String get asset => 'assets/signs/$key.jpg';
}

/// The 31 letter signs of the AASL (RGB Arabic Alphabets Sign Language) dataset.
/// Reference photos are real samples from that dataset (CC BY-SA 4.0, attributed).
/// Tips are generic hand-positioning practice tips, not invented sign content.
const signInfos = <SignInfo>[
  SignInfo('Alef', 'أ', 'ألف', 'Alef', 'ثبّت يدك واجعل راحتها باتجاه الكاميرا.', 'Hold your hand steady with the palm facing the camera.'),
  SignInfo('Beh', 'ب', 'باء', 'Beh', 'أبقِ الأصابع الممدودة متقاربة وواضحة.', 'Keep extended fingers close together and clearly visible.'),
  SignInfo('Teh', 'ت', 'تاء', 'Teh', 'تشبه إشارة الباء مع اختلاف بسيط؛ ثبّت اليد جيداً.', 'Similar to Beh with a small difference; hold steady.'),
  SignInfo('Theh', 'ث', 'ثاء', 'Theh', 'أظهر الأصابع الثلاثة بوضوح داخل الإطار.', 'Show the three fingers clearly inside the frame.'),
  SignInfo('Jeem', 'ج', 'جيم', 'Jeem', 'اجعل اليد في وضع مريح وواضح أمام الكاميرا.', 'Keep the hand in a clear, comfortable position.'),
  SignInfo('Hah', 'ح', 'حاء', 'Hah', 'قرّب اليد قليلاً إذا كانت بعيدة عن الكاميرا.', 'Move your hand closer if it appears small.'),
  SignInfo('Khah', 'خ', 'خاء', 'Khah', 'تجنب الخلفية المزدحمة خلف اليد.', 'Avoid a busy background behind your hand.'),
  SignInfo('Dal', 'د', 'دال', 'Dal', 'اثنِ الأصابع كما في الصورة المرجعية.', 'Curl the fingers as in the reference photo.'),
  SignInfo('thal', 'ذ', 'ذال', 'Thal', 'شبيهة بالدال؛ انتبه لوضع الإبهام.', 'Similar to Dal; mind the thumb position.'),
  SignInfo('Reh', 'ر', 'راء', 'Reh', 'مدّد الإصبع المطلوب بوضوح.', 'Extend the required finger clearly.'),
  SignInfo('Zain', 'ز', 'زاي', 'Zain', 'شبيهة بالراء؛ ثبّت اليد ثانية كاملة.', 'Similar to Reh; hold for a full second.'),
  SignInfo('Seen', 'س', 'سين', 'Seen', 'اجعل الأصابع الثلاثة متفرقة قليلاً وواضحة.', 'Keep the three fingers slightly apart and clear.'),
  SignInfo('Sheen', 'ش', 'شين', 'Sheen', 'شبيهة بالسين مع فرق بسيط في الوضع.', 'Similar to Seen with a small position difference.'),
  SignInfo('Sad', 'ص', 'صاد', 'Sad', 'افرد اليد كما في المرجع.', 'Flatten the hand as in the reference.'),
  SignInfo('Dad', 'ض', 'ضاد', 'Dad', 'انتبه لزاوية اليد بالنسبة للكاميرا.', 'Mind the hand angle relative to the camera.'),
  SignInfo('Tah', 'ط', 'طاء', 'Tah', 'ارفع اليد لمستوى الكاميرا.', 'Raise your hand to camera level.'),
  SignInfo('Zah', 'ظ', 'ظاء', 'Zah', 'شبيهة بالطاء؛ ثبّت الوضع لحظة أطول.', 'Similar to Tah; hold a moment longer.'),
  SignInfo('Ain', 'ع', 'عين', 'Ain', 'شكّل الحلقة بوضوح كما في الصورة.', 'Form the loop clearly as in the photo.'),
  SignInfo('Ghain', 'غ', 'غين', 'Ghain', 'شبيهة بالعين؛ انتبه لاتجاه اليد.', 'Similar to Ain; mind hand orientation.'),
  SignInfo('Feh', 'ف', 'فاء', 'Feh', 'أظهر الحلقة والأصابع الممدودة.', 'Show the loop and extended fingers.'),
  SignInfo('Qaf', 'ق', 'قاف', 'Qaf', 'اجمع الأصابع كما في المرجع.', 'Bring the fingers together as in the reference.'),
  SignInfo('Kaf', 'ك', 'كاف', 'Kaf', 'افتح الكف بشكل كامل.', 'Open the palm fully.'),
  SignInfo('Lam', 'ل', 'لام', 'Lam', 'اصنع زاوية قائمة بين الإبهام والسبابة.', 'Make a right angle between thumb and index.'),
  SignInfo('Meem', 'م', 'ميم', 'Meem', 'اثنِ الأصابع فوق الكف كما في الصورة.', 'Fold the fingers over the palm as shown.'),
  SignInfo('Noon', 'ن', 'نون', 'Noon', 'أظهر الإصبعين الممدودين بوضوح.', 'Show the two extended fingers clearly.'),
  SignInfo('Heh', 'ه', 'هاء', 'Heh', 'أبقِ اليد مسترخية ومقابلة للكاميرا.', 'Keep the hand relaxed and facing the camera.'),
  SignInfo('Waw', 'و', 'واو', 'Waw', 'شكّل الحلقة بالإبهام والسبابة.', 'Form the loop with thumb and index.'),
  SignInfo('Yeh', 'ي', 'ياء', 'Yeh', 'مدّد الخنصر كما في المرجع.', 'Extend the pinky as in the reference.'),
  SignInfo('Teh_Marbuta', 'ة', 'تاء مربوطة', 'Teh Marbuta', 'ثبّت الوضع لأنها أقل شيوعاً في التدريب.', 'Hold steady; less common in training data.'),
  SignInfo('Al', 'ال', 'ألف لام', 'Alif Lam', 'مدّد السبابة والوسطى معاً.', 'Extend index and middle together.'),
  SignInfo('Laa', 'لا', 'لام ألف', 'Lam Alef', 'اجمع وضع اللام والألف في إشارة واحدة.', 'Combine the Lam and Alef shape in one sign.'),
];

class Lesson {
  const Lesson(this.id, this.titleAr, this.titleEn, this.level, this.signKeys);
  final String id;
  final String titleAr;
  final String titleEn;
  final int level; // 1 beginner, 2 intermediate, 3 advanced
  final List<String> signKeys;
}

final lessons = <Lesson>[
  Lesson('b1', 'الحروف: أ - ج', 'Letters: Alef - Jeem', 1, ['Alef', 'Beh', 'Teh', 'Theh', 'Jeem']),
  Lesson('b2', 'الحروف: ح - ذ', 'Letters: Hah - Thal', 1, ['Hah', 'Khah', 'Dal', 'thal']),
  Lesson('b3', 'الحروف: ر - ش', 'Letters: Reh - Sheen', 1, ['Reh', 'Zain', 'Seen', 'Sheen']),
  Lesson('b4', 'الحروف: ص - ظ', 'Letters: Sad - Zah', 1, ['Sad', 'Dad', 'Tah', 'Zah']),
  Lesson('i1', 'الحروف: ع - ق', 'Letters: Ain - Qaf', 2, ['Ain', 'Ghain', 'Feh', 'Qaf']),
  Lesson('i2', 'الحروف: ك - ن', 'Letters: Kaf - Noon', 2, ['Kaf', 'Lam', 'Meem', 'Noon']),
  Lesson('i3', 'الحروف: ه - ي', 'Letters: Heh - Yeh', 2, ['Heh', 'Waw', 'Yeh']),
  Lesson('i4', 'إشارات مركبة: ال، لا، ة', 'Compound signs: Al, Laa, Teh Marbuta', 2, ['Al', 'Laa', 'Teh_Marbuta']),
  Lesson('a1', 'مراجعة شاملة ١', 'Full review 1', 3, ['Alef', 'Jeem', 'Seen', 'Sad', 'Ain', 'Kaf', 'Noon', 'Yeh']),
  Lesson('a2', 'مراجعة شاملة ٢', 'Full review 2', 3, ['Beh', 'Hah', 'Reh', 'Sheen', 'Tah', 'Ghain', 'Lam', 'Waw', 'Al']),
  Lesson('a3', 'الحروف المتشابهة', 'Confusing letter pairs', 3, ['Beh', 'Teh', 'Theh', 'Dal', 'thal', 'Reh', 'Zain', 'Seen', 'Sheen', 'Tah', 'Zah', 'Ain', 'Ghain']),
];

SignInfo? signByKey(String key) {
  for (final s in signInfos) {
    if (s.key == key) return s;
  }
  return null;
}

/// Map an Arabic letter (or simple English name) the user typed to a sign.
SignInfo? signForQuery(String q) {
  final s = q.trim();
  if (s.isEmpty) return null;
  for (final info in signInfos) {
    if (info.arabic == s) return info;
    if (info.nameAr == s) return info;
    if (info.nameEn.toLowerCase() == s.toLowerCase()) return info;
    if (info.key.toLowerCase() == s.toLowerCase()) return info;
  }
  return null;
}
