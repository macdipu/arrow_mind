# R8 keep rules for release builds (docs/RELEASE.md).

# WorkManager (pulled in by Google Mobile Ads) opens its Room database by
# reflection: Room looks up <Name>_Impl and calls its no-arg constructor.
# Without this, release builds crash at start-up with
# "Failed to create an instance of androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { <init>(); }
