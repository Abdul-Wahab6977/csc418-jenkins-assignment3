FROM node:22-bookworm-slim AS node

FROM jenkins/inbound-agent:latest-jdk21
USER root
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && node -v && npm -v && git --version && curl --version
USER jenkins
