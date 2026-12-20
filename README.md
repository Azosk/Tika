# Unofficial CLI container for Apache Tika™

Run the unchanged Apache Tika 4.3.0 CLI on Linux ARM64 or AMD64.
Java starts directly as UID/GID 1001 on Eclipse Temurin 21 JRE (Ubuntu Noble).
The image adds no server, wrapper, OCR engine or OS packages.

This independent, best-effort distribution has **no guaranteed maintenance,
support, security response, automatic updates or future releases**. The Apache
Software Foundation does not sponsor or endorse it.

## Run

```sh
image=ghcr.io/azosk/tika:4.3.0
docker run --rm "$image" --help
```

To build locally, run `docker build -t tika-cli:4.3.0 - < Dockerfile` from this
checkout and set `image=tika-cli:4.3.0`. The build checks the pinned SHA-512
of the [upstream ZIP](https://downloads.apache.org/tika/4.3.0/).

Mount only the files you want parsed in a readable `input` directory.
For example, in Bash:

```bash
opts=(--rm --network none --hostname localhost --read-only --cap-drop ALL
      --security-opt no-new-privileges --memory 512m --cpus 1
      --tmpfs /tmp:rw,noexec,nosuid,nodev,size=64m -v "$PWD/input:/input:ro")
docker run "${opts[@]}" "$image" -J /input/sample.pdf > result.json
docker run "${opts[@]}" "$image" --md /input/sample.xlsx > result.md
```

Use `-J` for recursive JSON with content, `-j` for metadata and `--md` for
Markdown. The hostname keeps offline Java logging from polluting stdout.
Temporary files need writable space. Adjust limits for your workload and
enforce an external timeout. Image-only scans may yield no text without OCR.

## Security and limitations

The pinned base includes Ubuntu `login` and `passwd` version
`1:4.13+dfsg1-4ubuntu3.2`, affected by high-severity
[CVE-2026-150246](https://ubuntu.com/security/CVE-2026-150246).
Ubuntu lists `1:4.13+dfsg1-4ubuntu3.4` as fixed. Exploitation involves a
privileged account-management operation with attacker-controlled arguments.
Normal CLI extraction does not invoke that operation. The packages remain
vulnerable. The example restrictions limit exposure and do not patch the image.

Other known vulnerabilities remain in the base. Scans can miss JVM, library
and parser issues. Assess the image for your own environment, isolate untrusted
documents and review [Apache Tika advisories](https://tika.apache.org/security.html).
[Report packaging vulnerabilities privately](https://github.com/Azosk/Tika/security/advisories/new)
with the image digest, architecture and a synthetic reproducer. Omit secrets
and private documents.

## Corresponding source and licenses

The companion OCI artifact covers both architectures. Download it without
a registry account using [ORAS](https://oras.land/docs/commands/oras_pull/)
in an empty directory:

```sh
oras pull ghcr.io/azosk/tika:4.3.0-source
sha256sum -c tika-4.3.0-source.tar.sha256
mkdir source
tar -xf tika-4.3.0-source.tar -C source
(cd source && sha256sum -c SHA256SUMS)
```

See `source/README.txt` for build instructions and `source/provenance/` for
both package inventories, source checksums, build records and license texts.
The archive includes these materials for redistribution:

- Exact Noble source packages, Debian build rules and patches for both images,
  including Berkeley DB 5.3 and its PAM and Cyrus SASL users. Both wget
  revisions are included. See `source/ubuntu/pool/main/`.
- [Temurin 21.0.13.1+2](https://github.com/adoptium/temurin21-binaries/releases/tag/jdk-21.0.13.1%2B2)
  sources, build scripts and container recipe. The runtime includes GPLv2
  with the Classpath Exception and other terms in `/opt/java/openjdk/legal`.
- Apache Tika sources and packaging, plus unmodified JHighlight 2.0.0 under
  CDDL 1.0. Its source, build files and license are in `source/tika/`.

Packaging is licensed under [Apache License 2.0](LICENSE). Each component
retains its own terms. Ubuntu package copyrights are in `/usr/share/doc`.
The complete Tika distribution, including LICENSE, NOTICE and plugin notices,
is preserved in `/opt/tika`. Apache Tika is copyright 2007–2026 The Apache
Software Foundation. Apache, Apache Tika and Tika are trademarks of the ASF.

## Release verification

Publication is manual. Verify the [ASF signature](https://downloads.apache.org/tika/KEYS)
against the [signing fingerprint](https://people.apache.org/keys/committer/tallison.asc),
check both base indexes, run native checks and scan both platforms. Match
all distributed layers to exact sources, including older package versions.
Verify the [Ubuntu snapshot](https://snapshot.ubuntu.com/ubuntu/20261216T030000Z/)
indexes and source hashes. Publish the source first and verify anonymous
retrieval before publishing the binary. Keep matching source freely accessible
while distributing the image. Record both digests and never overwrite a release.
