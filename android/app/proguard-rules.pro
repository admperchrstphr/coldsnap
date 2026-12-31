# ML Kit text recognition references optional script models (Chinese,
# Devanagari, Japanese, Korean) that ColdSnap does not bundle. Without these
# rules R8 fails release builds with "Missing class" errors.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
