# system-steamdeck

If you want to use this on your own: create your own nix store and ssh keypairs, replace my public keys with your own, and knock yourself out ;*

Build ISO using `just iso`

Use ventoy or whatever to boot into the ISO, run `install-offline`

Handle updates by running `just push` on the builder machine, make sure both are on the same LAN

This is all given pretty as-is, apologies in advance if you need to fix more things
