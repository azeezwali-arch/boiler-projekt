#!/bin/bash

echo "=== Misslyckade SSH-inloggningar (Ubuntu 26.04.1) ==="
sudo journalctl -t sshd --no-pager | awk '/Failed password|Invalid user/ {print $1, $2, $3, "->", substr($0, index($0,$6))}'

echo "----------------------------------------------------"
echo "Totalt antal misslyckade försök:"
sudo journalctl -t sshd --no-pager | grep -cE "Failed password|Invalid user"