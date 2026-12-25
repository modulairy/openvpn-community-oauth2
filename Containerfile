FROM alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS download
ARG TARGETARCH
RUN apk add --no-cache ca-certificates curl file xz \
    && case "$TARGETARCH" in \
         amd64) checksum=00bb327dcf7be4822b3a73595e40d104aeffe8ecea64cb33a29d7f763272e0d1; machine=x86-64 ;; \
         arm64) checksum=0cad22870815b9e720c03385a9e990785f88d0bdaa337d08b2ba17ee6e642ff7; machine=aarch64 ;; \
         *) exit 1 ;; \
       esac \
    && curl -fsSL "https://github.com/jkroepke/openvpn-auth-oauth2/releases/download/v2.4.2/openvpn-auth-oauth2_2.4.2_linux_${TARGETARCH}.tar.xz" -o /tmp/auth.tar.xz \
    && printf '%s  /tmp/auth.tar.xz\n' "$checksum" | sha256sum -c - \
    && mkdir -p /usr/share/licenses/openvpn-auth-oauth2 \
    && tar -xJf /tmp/auth.tar.xz -C /usr/local/bin openvpn-auth-oauth2 LICENSE.txt \
    && file /usr/local/bin/openvpn-auth-oauth2 | grep -q "$machine" \
    && mv /usr/local/bin/LICENSE.txt /usr/share/licenses/openvpn-auth-oauth2/LICENSE

FROM alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
RUN apk add --no-cache openvpn=2.7.10-r0 iptables iproute2 ca-certificates openssl \
    && mkdir -p /run/openvpn
COPY --from=download /usr/local/bin/openvpn-auth-oauth2 /usr/local/bin/openvpn-auth-oauth2
COPY --from=download /usr/share/licenses/openvpn-auth-oauth2/LICENSE /usr/share/licenses/openvpn-auth-oauth2/LICENSE
COPY start-openvpn.sh /usr/local/bin/start-openvpn
RUN chmod 0755 /usr/local/bin/start-openvpn
CMD ["/usr/local/bin/start-openvpn"]
