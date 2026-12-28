# SnapTranslate AI

A dark-mode reading assistant for camera/gallery OCR, pasted text, speech, offline summaries, and Arabic-English on-device translation.

## Android release

The generated Android app uses package ID `com.snaptranslate.ai.reader`, API 36, R8 code shrinking, resource shrinking, camera/internet permissions, and a custom launcher icon.

For Play Store signing, add these repository Actions secrets:

- `ANDROID_KEYSTORE_BASE64` — base64-encoded release keystore
- `ANDROID_STORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

The workflow writes the decoded keystore to the runner's temporary directory. If no signing secrets are configured, CI uses the generated debug key so APK compilation can still be verified; that APK is not suitable for store distribution.

## Offline behavior

Text recognition uses the bundled Google ML Kit Latin OCR model. Arabic text can be pasted or edited directly. Translation uses Google ML Kit on-device models; each language model may need one initial download while online. Summaries are generated locally with an extractive sentence-ranking algorithm.
