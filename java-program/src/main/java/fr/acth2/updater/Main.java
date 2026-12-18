package fr.acth2.updater;
import javax.swing.*;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;

public class Main {
    public static void main(String[] args) throws IOException {
        if (args.length < 2) {
            throw new IllegalArgumentException("Missing arguments.");
        }

        Path outdatedJar = Paths.get(args[0]);
        Path updatedJar = Paths.get(args[1]);

        if (!Files.isRegularFile(outdatedJar)) {
            throw new IOException("Replaced JAR does not exist: " + outdatedJar);
        }

        if (!Files.isRegularFile(updatedJar)) {
            throw new IOException("Replacer JAR does not exist: " + updatedJar);
        }

        Files.move(updatedJar, outdatedJar, StandardCopyOption.REPLACE_EXISTING);
        new ProcessBuilder("java", "-jar", outdatedJar.toAbsolutePath().toString()).inheritIO().start();
    }
}
