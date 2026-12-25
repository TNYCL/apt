#!/bin/sh
# Adds .deb files to the repository, rebuilds the package lists and signs them.
set -eu
key="TNYCL apt repository"
for deb in "$@"; do
    install -Dm644 "$deb" -t "$(dirname "$0")/pool/main"
done
cd "$(dirname "$0")"

dist=dists/stable
mkdir -p $dist/main/binary-amd64
apt-ftparchive --arch amd64 packages pool/main > $dist/main/binary-amd64/Packages
gzip -9nk -f $dist/main/binary-amd64/Packages
rm -f $dist/Release $dist/InRelease $dist/Release.gpg
apt-ftparchive \
    -o APT::FTPArchive::Release::Origin=TNYCL \
    -o APT::FTPArchive::Release::Label=TNYCL \
    -o APT::FTPArchive::Release::Suite=stable \
    -o APT::FTPArchive::Release::Codename=stable \
    -o APT::FTPArchive::Release::Architectures=amd64 \
    -o APT::FTPArchive::Release::Components=main \
    release $dist > Release.tmp
mv Release.tmp $dist/Release

gpg --yes --local-user "=$key" --clearsign -o $dist/InRelease $dist/Release
gpg --yes --local-user "=$key" --armor --detach-sign -o $dist/Release.gpg $dist/Release
gpg --export "=$key" > tnycl.gpg
echo "Signed. Commit and push to publish."
