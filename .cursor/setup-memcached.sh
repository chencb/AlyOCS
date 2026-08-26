#!/usr/bin/env bash
#
# Idempotent setup for a local SASL-enabled memcached server used to test AlyOCS.
# Aliyun OCS speaks the binary memcached protocol with SASL PLAIN auth, so a
# plain memcached is not enough — this configures a local server that mirrors it.
#
# Durable state only (package install + SASL user database). Starting the
# daemon happens per-boot in start-memcached.sh.
set -euo pipefail

OCS_TEST_USER="${OCS_TEST_USER:-devuser}"
OCS_TEST_SECRET="${OCS_TEST_SECRET:-devsecret}"

echo "[setup-memcached] installing memcached + SASL tooling ..."
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -qq
sudo apt-get install -y -qq memcached sasl2-bin libsasl2-modules

echo "[setup-memcached] creating SASL user '${OCS_TEST_USER}' ..."
printf '%s' "${OCS_TEST_SECRET}" | sudo saslpasswd2 -a memcached -c "${OCS_TEST_USER}" -p
sudo chmod 644 /etc/sasldb2

echo "[setup-memcached] writing SASL mechanism config ..."
sudo mkdir -p /usr/lib/sasl2 /etc/sasl2
for conf in /usr/lib/sasl2/memcached.conf /etc/sasl2/memcached.conf; do
  printf 'mech_list: plain\nsasldb_path: /etc/sasldb2\n' | sudo tee "${conf}" >/dev/null
done

echo "[setup-memcached] done. Registered SASL users:"
sudo sasldblistusers2 -f /etc/sasldb2
