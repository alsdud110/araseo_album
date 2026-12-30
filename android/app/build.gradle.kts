import java.security.MessageDigest

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.araseoalbum.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // 이름이 미확정이다. 이 ID로 스토어에 업로드하지 않는다(DECISIONS D-002).
        applicationId = "com.araseoalbum.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 30
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // 압축하면 메모리에 바로 연결할 수 없다.
    androidResources { noCompress += "onnx" }

    buildTypes {
        release {
            // 출시용 서명은 PART 10에서 만든다. 지금은 debug 키다.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// 이미지 모델은 104MB라 저장소에 넣지 않는다. tools/ai/make_model.py로 만든다.
// 1.32.0 공식 빌드에는 INTERNET 권한과 사용 지표 전송 코드가 들어 있다(파일을 열어 확인). 둘 다 없는 1.28.0으로 고정한다. DECISIONS D-037.
dependencies {
    implementation("com.microsoft.onnxruntime:onnxruntime-android") { version { strictly("1.28.0") } }
}

val checkImageModel = tasks.register("checkImageModel") {
    val model = file("src/main/assets/image_encoder.onnx")
    doLast {
        val need = "aa7bee105213cead1867ee4341ba89925541b72c9271cca3d49fcfd65e01ff75"
        if (!model.exists()) throw GradleException("이미지 모델이 없습니다. python tools/ai/make_model.py 를 먼저 실행하세요.")
        val md = MessageDigest.getInstance("SHA-256")
        model.inputStream().use { s -> val b = ByteArray(1 shl 20); while (true) { val n = s.read(b); if (n < 0) break; md.update(b, 0, n) } }
        if (md.digest().joinToString("") { "%02x".format(it) } != need) throw GradleException("이미지 모델이 기록과 다릅니다. 다시 만드세요.")
    }
}
tasks.named("preBuild") { dependsOn(checkImageModel) }

flutter {
    source = "../.."
}
