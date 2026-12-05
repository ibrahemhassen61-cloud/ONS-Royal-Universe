"""Add the required audio permissions to Flutter's generated app manifest."""
from pathlib import Path
import xml.etree.ElementTree as ET

manifest = Path("android/app/src/main/AndroidManifest.xml")
android = "http://schemas.android.com/apk/res/android"
ET.register_namespace("android", android)
attribute = f"{{{android}}}name"
tree = ET.parse(manifest)
root = tree.getroot()
declared = {element.get(attribute) for element in root.findall("uses-permission")}
for permission in (
    "android.permission.INTERNET",
    "android.permission.RECORD_AUDIO",
    "android.permission.MODIFY_AUDIO_SETTINGS",
):
    if permission not in declared:
        node = ET.Element("uses-permission", {attribute: permission})
        root.insert(0, node)
tree.write(manifest, encoding="utf-8", xml_declaration=True)
