#!/bin/bash
set -e
IP=192.168.56.110
IFACE=$(ip -o -4 addr show | awk -v ip="$IP" '$4 ~ ip {print $2}')

curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="server --node-ip $IP --flannel-iface $IFACE --write-kubeconfig-mode 644" sh -

until kubectl get nodes 2>/dev/null | grep -q " Ready"; do sleep 2; done
kubectl apply -f /vagrant/
