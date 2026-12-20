# Unofficial CLI container for Apache Tika™

Run the upstream Apache Tika 4.3.0 command line on Linux ARM64 or AMD64.
The image starts Java directly as UID/GID 1001. It adds no server, wrapper,
OCR engine or OS packages to Eclipse Temurin 21 JRE on Ubuntu Noble.

## Run

Build locally from this checkout. The registry tag is reserved for an approved release.

```sh
docker build -t tika-cli:4.3.0 - < Dockerfile
image=tika-cli:4.3.0
docker run --rm "$image" --help
```

After publication, set `image=ghcr.io/azosk/tika:4.3.0`. Put only the files
you want parsed in a readable `input` directory. For example, in Bash:

```bash
opts=(--rm --network none --hostname localhost --read-only --cap-drop ALL
      --security-opt no-new-privileges --memory 512m --cpus 1
      --tmpfs /tmp:rw,noexec,nosuid,nodev,size=64m -v "$PWD/input:/input:ro")
docker run "${opts[@]}" "$image" -J /input/sample.pdf > result.json
docker run "${opts[@]}" "$image" --md /input/sample.xlsx > result.md
```

Use `-J` for recursive JSON with content, `-j` for metadata and `--md` for
Markdown. The hostname keeps offline Java logging from polluting stdout.
Temporary files use the bounded writable tmpfs. Adjust limits for your workload.
Treat inputs and extracted content as untrusted. Enforce an external timeout.

## Security and maintenance

[Report packaging vulnerabilities privately](https://github.com/Azosk/Tika/security/advisories/new).
Include the image digest, architecture and a synthetic reproducer. Omit secrets
and private documents. See [upstream advisories](https://tika.apache.org/security.html)
for parser issues. Scanners may miss JVM, nested library and document-specific risks.

Before each release, verify the [ZIP, SHA-512 and detached signature](https://downloads.apache.org/tika/4.3.0/)
using [Tika KEYS](https://downloads.apache.org/tika/KEYS) and confirm the signer
independently. For 4.3.0 the [ASF committer key](https://people.apache.org/keys/committer/tallison.asc)
fingerprint is `184454FAD8697760F3E00D2E4A51A45B944FFD51`.
The build checks the pinned SHA-512. Review both base indexes, refresh pins
through a PR, rerun native checks and scan both images before publishing.
Older releases may move to the [ASF archive](https://archive.apache.org/dist/tika/).
Recheck redistribution terms and make corresponding source available for
components requiring it, including the JRE and Ubuntu packages.

## Manual publication

Only after approval, from the reviewed commit on a builder supporting both
platforms, authenticate with a GitHub token authorized to write packages.
Use a new versioned tag for packaging revisions. Never overwrite a release.

```sh
printf '%s' "$GHCR_TOKEN" | docker login ghcr.io -u "$GHCR_USER" --password-stdin
docker buildx build --platform linux/arm64,linux/amd64 \
  --label org.opencontainers.image.source=https://github.com/Azosk/Tika \
  -t ghcr.io/azosk/tika:4.3.0 --push - < Dockerfile
docker buildx imagetools inspect ghcr.io/azosk/tika:4.3.0
```

On first publication, set the GHCR package visibility to public and verify
anonymous pulls on both platforms. PR checks have no publication step.

## Attribution

Packaging is licensed under the [Apache License 2.0](LICENSE).
Apache Tika is copyright 2007–2026 The Apache Software Foundation.
Apache, Apache Tika and Tika are trademarks of The Apache Software Foundation.
This independent distribution is neither affiliated with nor endorsed by the ASF.

The complete upstream binary distribution, including LICENSE, NOTICE, plugin
notices and third-party terms, is preserved under `/opt/tika`.
Temurin includes GPLv2 with the Classpath Exception and additional terms in
`/opt/java/openjdk/legal`. Ubuntu packages retain their individual licenses
under `/usr/share/doc`. The packaging license does not replace those terms.
