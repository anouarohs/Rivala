import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "app.rivala.mobile"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    signingConfigs {
        create("release") {
            val keystoreProperties = Properties()
            val keystorePropertiesFile = rootProject.file("keystore.properties")

            if (keystorePropertiesFile.exists()) {
                keystorePropertiesFile.inputStream().use {
                    keystoreProperties.load(it)
                }

                keyAlias = keystoreProperties["keyAlias"]?.toString()
                keyPassword = keystoreProperties["keyPassword"]?.toString()
                storeFile = keystoreProperties["storeFile"]?.toString()?.let { file(it) }
                storePassword = keystoreProperties["storePassword"]?.toString()
            }
        }
    }

    defaultConfig {
        applicationId = "app.rivala.mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        // v18.3.74 — était 34, alors que `compileSdk` valait déjà 36.
        //
        // Google Play impose de viser une API récente pour publier : le palier
        // 35 est franchi depuis le 31/08/2025, et le palier 36 tombe le
        // 31/08/2026. Rester à 34 signifiait un REFUS d'upload au premier
        // envoi — pas une dégradation, un mur. On va directement à 36 : passer
        // par 35 aurait imposé de refaire l'exercice trois semaines plus tard.
        //
        // Ce que ça change au RUNTIME, et pourquoi c'est tenable ici :
        // l'edge-to-edge devient obligatoire (le contenu passe sous les barres
        // système, et l'échappatoire `windowOptOutEdgeToEdgeEnforcement` de
        // l'API 35 disparaît en 36). Vérifié avant de toucher la ligne :
        //   · 37 fichiers utilisent `SafeArea`
        //   · `arena_bottom_nav.dart:49` lit explicitement
        //     `MediaQuery.of(context).padding.bottom` — la barre d'onglets,
        //     le widget le plus exposé, gère déjà la zone de gestes
        //   · le shell est enveloppé dans un `SafeArea` (app_router.dart:783)
        //   · `statusBarColor` est déjà `transparent` (main.dart:182)
        //   · aucun `windowOptOutEdgeToEdgeEnforcement` à retirer
        //
        // `systemNavigationBarColor: Colors.black` (main.dart:184) devient un
        // no-op en API 35+ : la barre passe en transparence et l'app dessine
        // dessous. On le GARDE quand même — `minSdk` vaut 24, et la ligne
        // reste utile sur tout l'intervalle 24→34.
        //
        // NON VÉRIFIÉ SUR APPAREIL : ni émulateur ni Android réel ici. Les
        // goldens rendent à `MediaQuery` fixe, donc ils ne peuvent PAS
        // attraper une régression d'encarts. Un passage sur un Android 15/16
        // reste nécessaire avant publication — c'est un blocage founder, pas
        // une case à cocher.
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}
