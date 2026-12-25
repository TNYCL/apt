# apt.tnycl.com

The apt repository for [Stickle](https://github.com/TNYCL/stickle), served by GitHub Pages at https://apt.tnycl.com.

The Publish workflow looks for a new Stickle release every three hours, signs it and
adds it. To do it at once, run `gh workflow run publish.yml -R TNYCL/apt`. It needs the
secrets `APT_SIGNING_KEY` and `APT_SIGNING_PASSPHRASE`.

By hand: `./publish.sh FILE.deb`, then commit and push.
