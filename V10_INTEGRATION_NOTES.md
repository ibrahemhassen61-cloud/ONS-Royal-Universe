# ONS v10 integration notes

The v10 archive merges the v9 source/assets package with v4 requirements and empty asset-folder placeholders. The live GitHub project is a different Flutter codebase with Zego voice integration. **Do not replace its lib/main.dart or pubspec.yaml with v10 versions**: the v10 archive lacks live voice SDK and production backend.

This commit imports the v4 configuration reference only. The full 72MB v10 asset bundle is not uploaded in this commit. Assets are mostly static PNG variations; emoji packs are placeholders, not working animations. Remaining work: reconcile assets and pubspec, implement features, run Flutter analyzer/build, and test real voice flows.

Source package: ONS_Royal_v10_V9_Plus_V4_Merged.zip
