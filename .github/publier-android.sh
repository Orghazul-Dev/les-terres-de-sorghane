#!/usr/bin/env bash
# Publie l'APK Android dans sa propre version, sans devenir la « dernière version » : le launcher et le bouton Windows n'y touchent pas.
set -euo pipefail
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+$ ]] || { echo "Numéro de version invalide"; exit 1; }
APK=Les-Terres-de-Sorghane.apk; TAG="android-$VERSION"
[ "$(cat android/version.txt)" = "$VERSION" ] || { echo "La branche android contient la version $(cat android/version.txt)"; exit 1; }
if gh release view "$TAG" >/dev/null 2>&1; then echo "La version $TAG existe déjà"; exit 1; fi
grep -q "  $APK\$" android/empreinte.txt; (cd android && sha256sum --strict -c empreinte.txt)
AVANT=$(gh release view --json tagName -q .tagName)
gh release create "$TAG" --draft --latest=false --target main --title "Android $VERSION" --notes "" "android/$APK"
gh release edit "$TAG" --draft=false --latest=false
APRES=$(gh release view --json tagName -q .tagName)
[ "$AVANT" = "$APRES" ] || { gh release edit "$AVANT" --latest; echo "Dernière version remise à $AVANT"; }
echo "Android $VERSION publiée, dernière version Windows : $AVANT"
