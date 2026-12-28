import re
import shutil
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
APP_ID = "com.snaptranslate.ai.reader"
ANDROID_APP = ROOT / "android" / "app"
GRADLE_FILE = ANDROID_APP / "build.gradle.kts"
MANIFEST_FILE = ANDROID_APP / "src" / "main" / "AndroidManifest.xml"
ICON_SOURCE = ROOT / "tooling" / "android" / "snaptranslate_icon.xml"
PROGUARD_SOURCE = ROOT / "tooling" / "android" / "proguard-rules.pro"


def replace_once(pattern, replacement, text, label):
    updated, count = re.subn(pattern, replacement, text, count=1, flags=re.MULTILINE)
    if count != 1:
        raise RuntimeError(f"Could not configure generated Android {label}.")
    return updated


if not GRADLE_FILE.is_file():
    raise RuntimeError(f"Expected generated Gradle Kotlin file at {GRADLE_FILE}.")

gradle = GRADLE_FILE.read_text()
gradle = replace_once(
    r'^(\s*namespace\s*=\s*)"[^"]+"',
    rf'\g<1>"{APP_ID}"',
    gradle,
    "namespace",
)
gradle = replace_once(
    r'^(\s*applicationId\s*=\s*)"[^"]+"',
    rf'\g<1>"{APP_ID}"',
    gradle,
    "application ID",
)
gradle = replace_once(
    r'^(\s*compileSdk\s*=\s*).+$',
    r"\g<1>36",
    gradle,
    "compile SDK",
)
gradle = replace_once(
    r'^(\s*minSdk\s*=\s*).+$',
    r"\g<1>21",
    gradle,
    "minimum SDK",
)

if "val releaseKeystorePath = System.getenv(" not in gradle:
    gradle = gradle.replace(
        "android {\n",
        'val releaseKeystorePath = System.getenv("ANDROID_KEYSTORE_PATH")\n'
        'val releaseStorePassword = System.getenv("ANDROID_STORE_PASSWORD")\n'
        'val releaseKeyAlias = System.getenv("ANDROID_KEY_ALIAS")\n'
        'val releaseKeyPassword = System.getenv("ANDROID_KEY_PASSWORD")\n\n'
        "android {\n",
        1,
    )

if 'create("release") {' not in gradle:
    gradle = gradle.replace(
        "android {\n",
        'android {\n'
        '    signingConfigs {\n'
        '        create("release") {\n'
        "            if (!releaseKeystorePath.isNullOrBlank() && "
        "!releaseStorePassword.isNullOrBlank() && "
        "!releaseKeyAlias.isNullOrBlank() && "
        "!releaseKeyPassword.isNullOrBlank()) {\n"
        "                storeFile = file(releaseKeystorePath)\n"
        "                storePassword = releaseStorePassword\n"
        "                keyAlias = releaseKeyAlias\n"
        "                keyPassword = releaseKeyPassword\n"
        "            }\n"
        "        }\n"
        "    }\n\n",
        1,
    )

release_block = re.search(r"(?m)^(\s*)release\s*\{", gradle)
if release_block is None:
    raise RuntimeError("Could not find the generated release build type.")

release_indent = release_block.group(1)
release_settings = (
    f"{release_indent}    isMinifyEnabled = true\n"
    f"{release_indent}    isShrinkResources = true\n"
    f'{release_indent}    proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), '
    '"proguard-rules.pro")\n'
)
if "isMinifyEnabled = true" not in gradle:
    insert_at = release_block.end()
    gradle = gradle[:insert_at] + "\n" + release_settings + gradle[insert_at:]

signing_pattern = (
    r'(?m)^(\s*)signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)\s*$'
)
signing_expression = (
    "signingConfig = if (!releaseKeystorePath.isNullOrBlank() && "
    "!releaseStorePassword.isNullOrBlank() && "
    "!releaseKeyAlias.isNullOrBlank() && "
    "!releaseKeyPassword.isNullOrBlank()) "
    'signingConfigs.getByName("release") else signingConfigs.getByName("debug")'
)
gradle, signing_count = re.subn(
    signing_pattern,
    lambda match: f"{match.group(1)}{signing_expression}",
    gradle,
    count=1,
)
if signing_count == 0 and signing_expression not in gradle:
    release_block = re.search(r"(?m)^(\s*)release\s*\{", gradle)
    gradle = (
        gradle[: release_block.end()]
        + f"\n{release_block.group(1)}    {signing_expression}"
        + gradle[release_block.end() :]
    )

GRADLE_FILE.write_text(gradle)

if not MANIFEST_FILE.is_file():
    raise RuntimeError(f"Generated Android manifest not found at {MANIFEST_FILE}.")

manifest = MANIFEST_FILE.read_text()


def insert_manifest_entry(entry):
    application_tag = manifest.find("<application")
    if application_tag < 0:
        raise RuntimeError("Could not find the generated Android application tag.")
    return manifest[:application_tag] + f"{entry}\n    " + manifest[application_tag:]


for permission in (
    "android.permission.CAMERA",
    "android.permission.INTERNET",
):
    if permission not in manifest:
        manifest = insert_manifest_entry(
            f'<uses-permission android:name="{permission}" />'
        )
if "android.hardware.camera.any" not in manifest:
    manifest = insert_manifest_entry(
        '<uses-feature android:name="android.hardware.camera.any" '
        'android:required="false" />'
    )

if re.search(r'android:label="[^"]+"', manifest):
    manifest = re.sub(
        r'android:label="[^"]+"',
        'android:label="SnapTranslate AI"',
        manifest,
        count=1,
    )
else:
    manifest = manifest.replace(
        "<application",
        '<application android:label="SnapTranslate AI"',
        1,
    )

if re.search(r'android:icon="[^"]+"', manifest):
    manifest = re.sub(
        r'android:icon="[^"]+"',
        'android:icon="@drawable/snaptranslate_icon"',
        manifest,
        count=1,
    )
else:
    manifest = manifest.replace(
        "<application",
        '<application android:icon="@drawable/snaptranslate_icon"',
        1,
    )
MANIFEST_FILE.write_text(manifest)

for source_file in (
    *(ANDROID_APP / "src" / "main" / "kotlin").rglob("*.kt"),
    *(ANDROID_APP / "src" / "main" / "java").rglob("*.java"),
):
    source = source_file.read_text()
    updated, count = re.subn(
        r"(?m)^package\s+[\w.]+",
        f"package {APP_ID}",
        source,
        count=1,
    )
    if count:
        source_file.write_text(updated)

icon_directory = ANDROID_APP / "src" / "main" / "res" / "drawable"
icon_directory.mkdir(parents=True, exist_ok=True)
shutil.copyfile(ICON_SOURCE, icon_directory / "snaptranslate_icon.xml")
shutil.copyfile(PROGUARD_SOURCE, ANDROID_APP / "proguard-rules.pro")
