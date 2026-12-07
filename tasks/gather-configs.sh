#!/bin/bash
#MISE description="Fetch kubeconfigs for all clusters from Omni (service-account) into ~/.kube/config, with a short context per cluster"
set -euo pipefail

for cluster in management-cluster private-cluster public-cluster; do
  echo "═══ $cluster ═══"
  omnictl kubeconfig --cluster "$cluster" --service-account --user "$USER"
  merged="$(kubectl config get-contexts -o name | grep -E -- "-${cluster}-${USER}(-[0-9]+)?\$" | sort -V | tail -n 1 || true)"
  if [ -z "$merged" ]; then
    echo "✗ no merged context for $cluster" >&2
    exit 1
  fi
  short="${cluster%-cluster}"
  kubectl config set-context "$short" \
    --cluster="$(kubectl config view -o jsonpath="{.contexts[?(@.name==\"$merged\")].context.cluster}")" \
    --user="$(kubectl config view -o jsonpath="{.contexts[?(@.name==\"$merged\")].context.user}")" >/dev/null
  echo "✓ $cluster kubeconfig merged, short context $short"
done

echo ""
echo "✅ kubeconfigs fetched. Contexts:"
kubectl config get-contexts
