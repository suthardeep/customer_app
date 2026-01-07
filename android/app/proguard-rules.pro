# Add project specific ProGuard rules here.
# You can control the set of applied configuration files using the
# proguardFiles setting in build.gradle.

# Razorpay ProGuard rules
-keepattributes *Annotation*
-dontwarn com.razorpay.**
-keep class com.razorpay.** {*;}
-keep class com.razorpay.AnalyticsUtil {*;}
-keep class com.razorpay.BaseRazorpay {*;}
-keep class com.razorpay.ExternalWalletListener {*;}
-keep class com.razorpay.PaymentResultWithDataListener {*;}
-keep class com.razorpay.ValidateVPACallback {*;}
-optimizations !method/inlining/*
-keepclasseswithmembers class * {
  public void onPayment*(...);
}

# OkHttp (Razorpay dependency)
-dontwarn okhttp3.**
-dontwarn okio.**
-keep class okhttp3.** { *; }
-keep class okio.** { *; }
