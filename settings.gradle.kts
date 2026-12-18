pluginManagement {
    includeBuild("build-logic")
    repositories {
        google()
        mavenCentral()
    }
}

plugins {
    id("com.android.settings") version "9.4.1"
}

val vlcMajorVersion = if (providers.gradleProperty("forceVlc4").orNull?.toBoolean() == true) 4 else 3

extensions.configure<com.android.build.api.dsl.SettingsExtension> {
    // VLC Redesign: Android 5.0 (Android TV's first version) at least: the redesign's views use Android 5's API
    // (elevation, outlines, tints); a later one's calls are checked (util/RdCompat.kt). VideoLAN's 3.x: 17.
    minSdk = if (vlcMajorVersion == 3) 21 else 23
    targetSdk = 36
    compileSdk = 36
    buildToolsVersion = "36.0.0"
}

// Without a libvlcjni checkout from compile.sh, libVLC and the media library come from Maven.
if (file("libvlcjni").isDirectory) {
    include(":libvlcjni:libvlc", ":medialibrary")
}
include(
    ":application:tools",
    ":application:resources",
    ":application:mediadb",
    ":application:app",
    ":application:live-plot-graph",
    ":application:television",
    ":application:donations",
    ":application:remote-access-server",
    ":application:vlc-android",
    ":application:moviepedia",
    ":application:remote-access-client"
)
