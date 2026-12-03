#!/usr/bin/env bash
# Build support assets: fonts, certs, logo, splash, licenses
set -e
cd /home/z/my-project/work/apk/assets

# 1) Fonts: Vazirmatn (Persian) + JetBrainsMono (numbers)
mkdir -p fonts
for w in Regular Medium Bold; do
  curl -sL --max-time 60 -o "fonts/Vazirmatn-$w.woff2" \
    "https://cdn.jsdelivr.net/gh/rastikerdar/vazirmatn@v33.003/fonts/webfonts/Vazirmatn-$w.woff2"
done
curl -sL --max-time 60 -o "fonts/JetBrainsMono-Regular.woff2" \
  "https://raw.githubusercontent.com/JetBrains/JetBrainsMono/master/fonts/webfonts/JetBrainsMono-Regular.woff2"
ls -la fonts/

# 2) server.pem: self-signed pin certificate (parseable X.509)
KT=/usr/bin/keytool
$KT -genkeypair -alias polyvpn-pin -keyalg RSA -keysize 2048 -validity 3650 \
  -dname "CN=PolyVPN,O=PolyVPN,C=IR" \
  -storepass CHANGE_ME -keypass CHANGE_ME \
  -storetype PKCS12 -keystore /tmp/pin.p12 2>/dev/null
$KT -exportcert -rfc -alias polyvpn-pin -storepass CHANGE_ME \
  -storetype PKCS12 -keystore /tmp/pin.p12 > server.pem 2>/dev/null
head -1 server.pem

# 3) extra_roots.pem: current system CA bundle (public Mozilla roots)
cp /etc/ssl/certs/ca-certificates.crt extra_roots.pem
grep -c "BEGIN CERTIFICATE" extra_roots.pem

# 4) LICENSES.txt
cat > LICENSES.txt <<'EOF'
PolyVPN v5.0 — bundled licenses

- Vazirmatn font: (c) The Vazirmatn Project Authors, SIL Open Font License 1.1
  https://github.com/rastikerdar/vazirmatn
- JetBrainsMono font: (c) JetBrains, SIL Open Font License 1.1
  https://github.com/JetBrains/JetBrainsMono
- Xray-core: AGPL-3.0 / MIT dual license, https://github.com/XTLS/Xray-core
- AndroidLibXrayLite: MIT license, https://github.com/2dust/AndroidLibXrayLite
- GeoIP/GeoSite data: CC-BY-SA 4.0, https://github.com/v2fly/geoip, https://github.com/v2fly/domain-list-community
EOF
echo done
