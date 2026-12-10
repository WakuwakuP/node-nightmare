FROM node:26.15.0

RUN apt-get update -y
RUN apt-get install -y unzip curl ca-certificates xvfb x11-xkb-utils \
  xfonts-100dpi xfonts-75dpi xfonts-scalable xfonts-cyrillic x11-apps \
  clang libdbus-1-dev libdbus-glib-1-2 libgtk-3-0 libgtk2.0-dev \
  libnotify-dev libasound2-dev libcap-dev libcups2-dev libxtst-dev \
  libxss1 libnss3-dev gcc-multilib g++-multilib
# Electron 2 still links libgconf, which Debian 13 no longer ships.
RUN curl -fsSL -o /tmp/gconf2-common.deb http://deb.debian.org/debian/pool/main/g/gconf/gconf2-common_3.2.6-8_all.deb \
 && curl -fsSL -o /tmp/libgconf-2-4.deb http://deb.debian.org/debian/pool/main/g/gconf/libgconf-2-4_3.2.6-8_amd64.deb \
 && echo '5218279eba249d1b0cdc673e4b51aed06b89b212e49d89d93229f7a6d58ae63d  /tmp/gconf2-common.deb' | sha256sum -c - \
 && echo '0fad57869b4074899625e2747afefbf32318224ede8e17c59d0ed2a703d0f095  /tmp/libgconf-2-4.deb' | sha256sum -c - \
 && dpkg -i /tmp/gconf2-common.deb /tmp/libgconf-2-4.deb \
 && rm -f /tmp/gconf2-common.deb /tmp/libgconf-2-4.deb
# COPY ./xvfbd /usr/local/bin
# RUN chmod 755 /usr/local/bin/xvfbd

# npm 11 fails with "Tracker idealTree already exists" when installing at /.
# electron@2 extract-zip truncates the binary on Node 26, so re-extract with unzip.
RUN mkdir -p /app
WORKDIR /app
RUN npm install nightmare \
 && npm install-scripts approve electron \
 && npm rebuild electron \
 && unzip -o /root/.electron/electron-v2.0.18-linux-x64.zip -d node_modules/electron/dist \
 && printf '%s' dist/electron > node_modules/electron/path.txt
COPY --chown=node:node entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
