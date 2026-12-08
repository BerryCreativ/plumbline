#!/bin/sh
# Deploy the package and the realm with gnokey.
#
#   KEY=<key name> KEYHOME=<gnokey home> sh scripts/deploy.sh
#
# Defaults point at the Onyx testnet. For a local gnodev node use
#   CHAINID=dev REMOTE=127.0.0.1:26657
# The key's password is read from the PASSFILE file (one line).
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
KEY=${KEY:?set KEY}
KEYHOME=${KEYHOME:?set KEYHOME}
PASSFILE=${PASSFILE:?set PASSFILE}
CHAINID=${CHAINID:-onyx-1}
REMOTE=${REMOTE:-https://rpc.onyx.testnets.gno.land:443}
GNOKEY=${GNOKEY:-gnokey}

addr=$($GNOKEY list --home "$KEYHOME" | grep -o 'g1[a-z0-9]\{38\}' | head -1)
echo "deployer: $addr"

deploy() { # <pkgpath> <dir>
  echo "deploying $1"
  $GNOKEY maketx addpkg --home "$KEYHOME" --insecure-password-stdin \
    -pkgpath "$1" -pkgdir "$2" \
    -gas-fee 150000ugnot -gas-wanted 100000000 \
    -broadcast -chainid "$CHAINID" -remote "$REMOTE" "$KEY" < "$PASSFILE"
}

deploy "gno.land/p/$addr/plumbline/v1" "$here/p/plumbline"
# let the first transaction land so the account sequence moves on
sleep "${WAIT:-10}"
deploy "gno.land/r/$addr/plumbline/v1" "$here/r/plumbline"
