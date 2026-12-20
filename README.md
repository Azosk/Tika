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

## Corresponding source

Release gate for 4.3.0 — keep the binary unpublished until the base security
review and the source checks below pass. The proposed companion artifact is
`ghcr.io/azosk/tika:4.3.0-source`. It is a source archive for both architectures.
No release is available yet.

1. Inventory **both** final images and their lower layers. Save the platform
   digests, package copyrights, Java `release` files and the output of
   `dpkg-query -W -f='${Package}\t${Version}\t${source:Package}\t${source:Version}\n'`.
   Include earlier package versions still distributed in layers. Exclude the
   build-only BusyBox stage. Recheck this inventory whenever a digest changes.
2. For this pin, 136 Ubuntu binaries per architecture map to 90 distinct
   source/version pairs across both. Include wget `1.21.4-1ubuntu4.6` on ARM64
   and `1.21.4-1ubuntu4.5` on AMD64. Match exact versions including epochs in
   [Ubuntu snapshot](https://snapshot.ubuntu.com/ubuntu/20261216T030000Z/)
   Noble main, updates and security. Verify InRelease signatures and Sources
   hashes, then collect every listed file, including .dsc, upstream tarballs,
   Debian packaging, patches and build rules. Verify all SHA-256 hashes.
3. Include [Temurin 21.0.13.1+2](https://github.com/adoptium/temurin21-binaries/releases/tag/jdk-21.0.13.1%2B2)
   `OpenJDK21U-jdk-sources_21.0.13.1_2.tar.gz` and both Linux JRE build records.
   Match JDK revision `8799347eca78`. Archive the exact
   [build scripts](https://github.com/adoptium/temurin-build/tree/8d9fd6fa96e5066571a13823b07c2934e5958d8b)
   and [container recipe and entrypoint](https://github.com/adoptium/containers/tree/096c19a394b8260a6e096b2a5766adbb13ed4ce1/21/jre/ubuntu/noble).
4. Include the signed Apache source ZIP, this packaging commit, license texts
   and notices. Check bundled libraries separately. Include the unmodified
   [JHighlight 2.0.0 sources, build files and dual-license texts](https://github.com/codelibs/jhighlight/tree/jhighlight-2.0.0).
   Review third-party terms, including Berkeley DB and the JRE's native libraries.
5. Prepare a checksummed archive with source manifests and build instructions.
   Verify completeness, source permissions, notices and any relinking requirements.
   [GPLv2 §3](https://www.gnu.org/licenses/old-licenses/gpl-2.0.html),
   [GPLv3 §6](https://www.gnu.org/licenses/gpl-3.0.html) and
   [LGPLv2.1 §§4–6](https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html)
   govern different components. The Classpath Exception does not waive source
   obligations for the runtime itself. Stop if any source or right is unclear.
6. After approval, publish the archive first as a public OCI artifact under
   the companion tag in the same GHCR repository. Document anonymous retrieval
   and its digest beside the binary in the package description and release notes.
   Test a clean anonymous download, checksum verification and unpacking before
   pushing the binary. Record both platform digests and the source digest together.
   Keep source freely accessible for the entire distribution period and retain
   prior versions. Upstream links and a package inventory alone are insufficient.
   Confirm equivalent access for recipients before relying on this procedure.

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

Verify anonymous pulls on both platforms and repeat the source download check.
PR checks have no publication step.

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
