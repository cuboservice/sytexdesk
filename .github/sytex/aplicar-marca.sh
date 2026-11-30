#!/usr/bin/env bash
# Aplica a marca SytexDesk e o servidor próprio sobre o código do RustDesk antes do build.
# Roda no CI (Windows/git-bash e macOS); usa perl em vez de sed para não depender de GNU/BSD.
# Cada troca falha o build se o padrão não existir mais: um upstream novo não passa em silêncio.
set -euo pipefail
cd "$(dirname "$0")/../.."

APP_NAME="SytexDesk"
EMPRESA="SYTEX"
BUNDLE_ID="br.com.sytex.sytexdesk"
# Servidor próprio (hbbs/hbbr). A chave é a PÚBLICA do servidor, não é segredo.
SERVIDOR="54.20.80.45"
CHAVE_PUBLICA="r+GP59fE5UXypmLlV+wikJ4UatOuzNnoX9yTqybtua8="
# Servidor de contas próprio (lejianwen/rustdesk-api atrás do túnel): login, catálogo, lista de máquinas.
API_SERVER="https://desk.sytex.com.br"

ICONES=.github/sytex/icones

# trocar <arquivo> <regex perl> <substituição>: substitui todas as ocorrências e exige pelo menos uma.
trocar() {
  local arq=$1 de=$2 para=$3
  DE="$de" PARA="$para" perl -0pi -e '$n += s/$ENV{DE}/$ENV{PARA}/g; END { exit($n ? 0 : 3) }' "$arq" ||
    { echo "::error::padrão não encontrado em $arq: $de"; exit 1; }
}

# --- Servidor e nome (hbb_common é submódulo, por isso vai por patch e não por commit) ---
CFG=libs/hbb_common/src/config.rs
trocar "$CFG" 'RENDEZVOUS_SERVERS: &\[&str\] = &\["rs-ny\.rustdesk\.com"\]' "RENDEZVOUS_SERVERS: &[&str] = &[\"$SERVIDOR\"]"
trocar "$CFG" 'RS_PUB_KEY: &str = "OeVuKk5nlHiXp\+APNn0Y3pC1Iwpwn44JGqrQCsWqmBw="' "RS_PUB_KEY: &str = \"$CHAVE_PUBLICA\""
trocar "$CFG" 'APP_NAME: RwLock<String> = RwLock::new\("RustDesk"\.to_owned\(\)\)' "APP_NAME: RwLock<String> = RwLock::new(\"$APP_NAME\".to_owned())"

# --- Contas e versão: nada fala com os servidores da RustDesk ---
# Sem api-server configurado e com servidor embutido o cliente cairia em http://<servidor>:21114, que não é público.
trocar src/common.rs '"https://admin\.rustdesk\.com"\.to_owned\(\)' "\"$API_SERVER\".to_owned()"
# A checagem de versão já não roda em cliente com outro nome (is_custom_client); a URL troca por garantia.
trocar libs/hbb_common/src/lib.rs '"https://api\.rustdesk\.com/version/latest"' "\"$API_SERVER/version/latest\""

# --- Ícones ---
for f in icon.png mac-icon.png 32x32.png 64x64.png 128x128.png 128x128@2x.png icon.ico tray-icon.ico \
         mac-tray-dark-x2.png mac-tray-light-x2.png; do
  cp "$ICONES/$f" "res/$f"
done
cp "$ICONES/app_icon.ico" flutter/windows/runner/resources/app_icon.ico
cp "$ICONES/AppIcon.icns" flutter/macos/Runner/AppIcon.icns
cp "$ICONES/flutter-icon.png" flutter/assets/icon.png
cp "$ICONES/icon.svg" flutter/assets/icon.svg

# --- Windows: metadados do executável (o copyright da Purslane fica, é a atribuição da AGPL) ---
for t in Cargo.toml libs/portable/Cargo.toml; do
  trocar "$t" 'ProductName = "RustDesk"' "ProductName = \"$APP_NAME\""
  trocar "$t" 'FileDescription = "RustDesk Remote Desktop"' "FileDescription = \"$APP_NAME\""
done
RC=flutter/windows/runner/Runner.rc
trocar "$RC" '"ProductName", "RustDesk"' "\"ProductName\", \"$APP_NAME\""
trocar "$RC" '"FileDescription", "RustDesk Remote Desktop"' "\"FileDescription\", \"$APP_NAME\""
trocar "$RC" '"CompanyName", "Purslane Tech Pte\. Ltd\."' "\"CompanyName\", \"$EMPRESA\""

# --- macOS: nome do .app, bundle id próprio (não colide com o RustDesk oficial no TCC) e esquema de link ---
trocar flutter/macos/Runner/Configs/AppInfo.xcconfig 'PRODUCT_NAME = RustDesk' "PRODUCT_NAME = $APP_NAME"
trocar flutter/macos/Runner/Configs/AppInfo.xcconfig 'PRODUCT_BUNDLE_IDENTIFIER = com\.carriez\.flutterHbb' "PRODUCT_BUNDLE_IDENTIFIER = $BUNDLE_ID"
trocar flutter/macos/Runner.xcodeproj/project.pbxproj 'PRODUCT_BUNDLE_IDENTIFIER = com\.carriez\.rustdesk;' "PRODUCT_BUNDLE_IDENTIFIER = $BUNDLE_ID;"
trocar flutter/macos/Runner/Base.lproj/MainMenu.xib 'customModule="RustDesk"' "customModule=\"$APP_NAME\""
trocar flutter/macos/Runner/Info.plist '<string>com\.carriez\.rustdesk</string>' "<string>$BUNDLE_ID</string>"
trocar flutter/macos/Runner/Info.plist '<string>rustdesk</string>' "<string>$(echo "$APP_NAME" | tr '[:upper:]' '[:lower:]')</string>"
# build.py copia o binário "service" para dentro do .app pelo nome fixo.
trocar build.py 'Release/RustDesk\.app/Contents/MacOS/' "Release/$APP_NAME.app/Contents/MacOS/"

echo "Marca $APP_NAME aplicada (servidor $SERVIDOR, contas $API_SERVER)."
