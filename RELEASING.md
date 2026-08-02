# Releasing YouTube Live Notifications

## Repository contents

Commit the source code, tests, resources, scripts, and GitHub workflows. Do not commit `.build/`, `.swiftpm/`, `dist/`, `.DS_Store`, or Xcode user data. These files are covered by `.gitignore`.

The `dist/` directory is generated from source. Its ZIP archive belongs on the corresponding GitHub release, not in Git history.

## First push to GitHub

The local repository already uses `git@github.com:dmarcosl/youtube-live-notifications.git` as `origin`.

```bash
./Scripts/check-repository-hygiene.sh
swift run YTNCoreTests
./Tests/ReleasePackagingTests.sh
git status
git add .
git commit -m "Initial release"
git branch -M main
git push -u origin main
```

Review `git status` before committing. The ignored build directories should not appear.

## Create a release

1. Update `CFBundleShortVersionString` and `CFBundleVersion` in `Resources/Info.plist`.
2. Update the expected version in `Tests/ReleasePackagingTests.sh`.
3. Run the checks and create a local archive:

   ```bash
   ./Scripts/check-repository-hygiene.sh
   swift run YTNCoreTests
   ./Tests/ReleasePackagingTests.sh
   ./Scripts/package-release.sh
   ```

4. Commit and push the version change.
5. Create and push an annotated tag matching the app version:

   ```bash
   git tag -a v0.1 -m "YouTube Live Notifications 0.1"
   git push origin v0.1
   ```

Pushing a `v*` tag starts `.github/workflows/release.yml`. The workflow validates that the tag matches the version in `Info.plist`, runs all checks, builds a fresh app, creates the ZIP, and publishes a GitHub release with generated notes.

## Signing and notarization

The current build uses an ad-hoc signature, which is suitable for local development and testing. A public download may trigger Gatekeeper warnings.

For a polished public release outside the Mac App Store, sign the app with an Apple **Developer ID Application** certificate, enable the hardened runtime, submit the archive with `notarytool`, and staple the notarization ticket before publishing it. These steps require an Apple Developer Program account and credentials, so they are not enabled in the public workflow.
