#!/bin/bash
set -e
IP=192.168.56.110
IFACE=$(ip -o -4 addr show | awk -v ip="$IP" '$4 ~ ip {print $2}')

curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="server --node-ip $IP --flannel-iface $IFACE --write-kubeconfig-mode 644" sh -

# wait for the token, then share it
until [ -f /var/lib/rancher/k3s/server/node-token ]; do sleep 2; done
cp /var/lib/rancher/k3s/server/node-token /vagrant/token
