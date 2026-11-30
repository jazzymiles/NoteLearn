#!/bin/sh
set -eu

# AppKit reads Credits.rtf when the user opens the standard About panel.
assets="$TARGET_BUILD_DIR/$FRAMEWORKS_FOLDER_PATH/App.framework/Resources/flutter_assets"
resources="$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH"
scratch=$(mktemp -d "$DERIVED_FILE_DIR/NoteLearnCredits.XXXXXX")
trap 'rm -rf "$scratch"' EXIT

{
  printf '%s\n' 'Bravura — Steinberg Media Technologies GmbH' \
    'Upright Piano KW — FreePats' \
    'Material Icons — Google' \
    'Cupertino Icons — Vladimir Kharlampidi' \
    'Flutter, Dart and third-party software'
  printf '\n'
  cat "$SRCROOT/Runner/Resources/AdditionalNotices.txt"
  printf '\n\nBravura\n\n'
  cat "$assets/assets/fonts/Bravura-LICENSE.txt"
  printf '\n\nUpright Piano KW\n\n'
  cat "$assets/assets/soundfonts/UprightPianoKW-LICENSE.txt"
  printf '\n\nFlutter, Dart and third-party software\n\n'
  /usr/bin/gzip -dc "$assets/NOTICES.Z"
} > "$scratch/credits.txt"

/usr/bin/textutil -convert rtf -format txt -encoding UTF-8 -font Helvetica \
  -fontsize 12 -output "$scratch/Credits.rtf" "$scratch/credits.txt"
mv "$scratch/Credits.rtf" "$resources/Credits.rtf"
