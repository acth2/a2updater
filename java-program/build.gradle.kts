plugins {
    id("java")
}

group = "fr.acth2.updater"
version = "1.0-SNAPSHOT"

repositories {
    mavenCentral()
}

dependencies {
    testImplementation(platform("org.junit:junit-bom:5.10.0"))
    testImplementation("org.junit.jupiter:junit-jupiter")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

tasks.test {
    useJUnitPlatform()
}


tasks.jar {
    archiveBaseName.set("a2util-updater")

    manifest {
        attributes(
            "Main-Class" to "fr.acth2.updater.Main"
        )
    }
}