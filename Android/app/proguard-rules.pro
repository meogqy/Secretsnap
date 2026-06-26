# ============================================
# SecretSnap / Photok ProGuard / R8 rules
# Goal: shrink resources + obfuscate, with keep rules for reflection.
# Compatible with both R8 standard and fullMode.
# ============================================

# Keep readable stack traces
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Keep generic info (Gson)
-keepattributes Signature,InnerClasses,EnclosingMethod
# Keep annotations
-keepattributes *Annotation*,RuntimeVisible*Annotations,AnnotationDefault

# ──────── Kotlin / Coroutines ────────
-keepclassmembers class kotlinx.coroutines.** {
    volatile <fields>;
}
-dontwarn kotlinx.coroutines.debug.**

# ──────── Hilt / Dagger ────────
-keep class * extends dagger.hilt.android.internal.managers.ViewComponentManager$FragmentContextWrapper
-keep class * extends dagger.hilt.internal.GeneratedComponent
-keep class dagger.hilt.android.internal.lifecycle.HiltViewModelFactory { *; }

# ──────── AndroidX / Lifecycle / Navigation ────────
-keep class androidx.lifecycle.** { *; }
-keep class androidx.navigation.** { *; }

# ──────── Room ────────
-keep class * extends androidx.room.RoomDatabase
-keep @androidx.room.Entity class *
-keep @androidx.room.Dao class *
-keepclassmembers class * {
    @androidx.room.* <methods>;
}

# ──────── Compose runtime ────────
-keep class androidx.compose.runtime.** { *; }
-keepclassmembers class * {
    @androidx.compose.runtime.Composable <methods>;
}

# ──────── Gson ────────
-keep class com.google.gson.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# ──────── Coil ────────
-keep class coil.** { *; }
-dontwarn coil.**

# ──────── Media3 / ExoPlayer ────────
-keep class androidx.media3.** { *; }
-dontwarn androidx.media3.**

# ──────── Timber ────────
-keep class timber.log.** { *; }
-dontwarn timber.log.**

# ──────── Tink (Google encryption, used by androidx.security) ────────
-keep class com.google.crypto.tink.** { *; }
-keep class com.google.crypto.tink.proto.** { *; }
-dontwarn com.google.errorprone.annotations.**

# ──────── BCrypt (jBCrypt) ────────
-keep class org.mindrot.jbcrypt.** { *; }

# ──────── Our own model & database (Gson + Room) ────────
-keep class com.secretsnap.app.model.** { *; }
-keep class com.secretsnap.app.model.database.** { *; }
-keepclassmembers class com.secretsnap.app.model.** {
    <fields>;
}

# ──────── Telemetry ────────
-dontwarn com.telemetrydeck.**

# ──────── Misc noise ────────
-dontwarn java.lang.invoke.StringConcatFactory
-dontwarn org.bouncycastle.**
-dontwarn org.conscrypt.**
-dontwarn org.openjsse.**

# Keep Kotlin metadata for reflection
-keep class kotlin.Metadata { *; }
