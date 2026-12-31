#!/usr/bin/env bash
# Assemble une version : manifeste + paquet du dépôt, installateur repris de la dernière version en ligne.
set -euo pipefail
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Numéro de version invalide"; exit 1; }
D="versions/$VERSION"; EXE=Installer-Les-Terres-de-Sorghane.exe
[ -f "$D/manifest.json" ] && [ -f "$D/paquet-$VERSION.bin" ] && [ -f "$D/empreintes.txt" ] || { echo "Fichiers absents dans $D"; exit 1; }
if gh release view "v$VERSION" >/dev/null 2>&1; then echo "La version v$VERSION existe déjà"; exit 1; fi
T=$(mktemp -d); cp "$D/manifest.json" "$D/paquet-$VERSION.bin" "$T/"
gh release download --pattern "$EXE" --dir "$T"
# Les trois empreintes doivent correspondre, sinon rien n'est publié.
for f in "$EXE" manifest.json "paquet-$VERSION.bin"; do grep -q "  $f\$" "$D/empreintes.txt" || { echo "Empreinte manquante : $f"; exit 1; }; done
cp "$D/empreintes.txt" "$T/"; (cd "$T" && sha256sum --strict -c empreintes.txt)
# Brouillon d'abord : les joueurs ne voient la version qu'une fois complète.
gh release create "v$VERSION" --draft --target main --title "Version $VERSION" --notes "" "$T/$EXE" "$T/manifest.json" "$T/paquet-$VERSION.bin"
gh release edit "v$VERSION" --draft=false --latest
echo "Version $VERSION publiée"
