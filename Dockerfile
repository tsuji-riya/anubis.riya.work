# 配信用サーバーは Go 標準ライブラリだけで自作する (server/)。
# 静的リンクなので実行イメージは scratch にバイナリだけを入れられる。
FROM --platform=$BUILDPLATFORM golang:1.27-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS server
WORKDIR /src
COPY server/ ./
ARG TARGETOS TARGETARCH
RUN go test ./... \
 && CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH \
    go build -trimpath -ldflags='-s -w -buildid=' -o /server .

# distroless ですらなく scratch。OS パッケージもシェルもライブラリも無いので、
# nginx + Alpine に付いていた脆弱性 (code scanning 72 件) が丸ごと消える。
# HTML に Cache-Control: no-store を付ける挙動はサーバー側に移した (旧 nginx-no-store.conf)。
FROM scratch
COPY --from=server /server /server
COPY site/ /srv/
USER 65534:65534
EXPOSE 8080
ENTRYPOINT ["/server"]
