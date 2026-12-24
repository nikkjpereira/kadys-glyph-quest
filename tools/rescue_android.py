"""Apply the preview-only integration to a fresh Godot export template."""
from pathlib import Path
import zipfile

root = Path("android/build")
root.mkdir(parents=True, exist_ok=True)
with zipfile.ZipFile(Path.home()/".local/share/godot/export_templates/4.7.2.stable/android_source.zip") as source:
    source.extractall(root)
(root.parent/".build_version").write_text("4.7.2.stable")
(root/".gdignore").touch()
(root/"gradlew").chmod(0o755)

def patch(path, key, addition):
    file = root/path
    data = file.read_text()
    assert key in data, path
    file.write_text(data.replace(key, addition, 1))

patch("build.gradle", "\ndependencies {", '\ndependencies {\n    implementation "com.google.android.gms:play-services-ads:24.5.0"')
patch("src/main/AndroidManifest.xml", "</application>", """
        <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID"
            android:value="ca-app-pub-3940256099942544~3347511713" />
    </application>""")
patch("src/main/java/com/godot/game/GodotApp.java", "extends GodotActivity {",
      "extends GodotActivity {\n" + Path("tools/rescue.java.inc").read_text())
