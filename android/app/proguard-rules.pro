# Preserve all Razorpay annotations and classes
-keepattributes *Annotation*
-dontwarn com.razorpay.**
-keep class com.razorpay.** {*;}

# Disable inlining of methods
-optimizations !method/inlining/

# Keep payment callback methods
-keepclasseswithmembers class * {
    public void onPayment*(...);
}
