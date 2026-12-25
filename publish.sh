#!/bin/sh
# Adds .deb files to the repository, rebuilds the package lists and signs them.
set -eu
key="=TNYCL apt repository"
gpg --list-secret-keys "$key" > /dev/null
# Without a passphrase file, gpg opens a window that asks for it.
sign() {
    gpg --yes ${PASSPHRASE_FILE:+--batch --pinentry-mode loopback --passphrase-file "$PASSPHRASE_FILE"} \
        --local-user "$key" "$@"
}
for deb in "$@"; do
    install -Dm644 "$deb" -t "$(dirname "$0")/pool/main"
done
cd "$(dirname "$0")"

lists=main/binary-amd64
mkdir -p dists/stable/$lists
dpkg-scanpackages --arch amd64 --multiversion pool/main > dists/stable/$lists/Packages
cd dists/stable
gzip -9nk -f $lists/Packages
{
    echo "Origin: TNYCL"
    echo "Label: TNYCL"
    echo "Suite: stable"
    echo "Codename: stable"
    echo "Architectures: amd64"
    echo "Components: main"
    echo "Date: $(LC_ALL=C date -uR)"
    echo "SHA256:"
    for list in $lists/Packages $lists/Packages.gz; do
        echo " $(sha256sum $list | cut -d' ' -f1) $(stat -c %s $list) $list"
    done
} > Release

sign --clearsign -o InRelease Release
sign --armor --detach-sign -o Release.gpg Release
gpg --export "$key" > ../../tnycl.gpg
echo "Signed. Commit and push to publish."
