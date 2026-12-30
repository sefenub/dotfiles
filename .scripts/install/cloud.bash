#!/usr/bin/env bash
# Cloud CLIs: gcloud, aws, az, terraform, kubectl.
. "$(dirname "$(readlink -f "$0")")/lib.bash"

# gcloud: Google Cloud CLI. kubectl: Kubernetes CLI, shipped in the same repo.
# Installed from Google's apt/dnf repo, which disables `gcloud components install`.
# Components are separate packages instead (google-cloud-cli-<component>), like
# gke-gcloud-auth-plugin, which kubectl needs to log in to GKE clusters.
# https://docs.cloud.google.com/sdk/docs/install-sdk
# https://docs.cloud.google.com/sdk/docs/components
# https://docs.cloud.google.com/kubernetes-engine/docs/how-to/cluster-access-for-kubectl
info "gcloud + kubectl (both from Google's repo)"
if ! have gcloud || ! have kubectl || ! have gke-gcloud-auth-plugin; then
    if [ "$PM" = dnf ]; then
        repo=$(mktemp)
        cat > "$repo" <<'EOF'
[google-cloud-cli]
name=Google Cloud CLI
baseurl=https://packages.cloud.google.com/yum/repos/cloud-sdk-el9-x86_64
enabled=1
gpgcheck=1
repo_gpgcheck=0
gpgkey=https://packages.cloud.google.com/yum/doc/rpm-package-key.gpg
EOF
        run sudo install -m 644 "$repo" /etc/yum.repos.d/google-cloud-cli.repo
        rm -f "$repo"
        pkg libxcrypt-compat
    elif ! apt_has google-cloud-cli; then
        apt_repo google-cloud-cli https://packages.cloud.google.com/apt/doc/apt-key.gpg \
            https://packages.cloud.google.com/apt cloud-sdk main
    fi
    pkg google-cloud-cli kubectl google-cloud-cli-gke-gcloud-auth-plugin
fi

# terraform: infrastructure as code. From HashiCorp's apt/dnf repo.
# https://developer.hashicorp.com/terraform/install
info "terraform"
if ! have terraform; then
    if [ "$PM" = dnf ]; then
        run sudo curl -fsSL https://rpm.releases.hashicorp.com/fedora/hashicorp.repo \
            -o /etc/yum.repos.d/hashicorp.repo
    elif ! apt_has terraform; then
        apt_repo hashicorp https://apt.releases.hashicorp.com/gpg \
            https://apt.releases.hashicorp.com "$(ubuntu_codename)" main
    fi
    pkg terraform
fi

# az: Azure CLI. Fedora packages it; apt uses Microsoft's repo.
# https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-linux
info "az"
if ! have az; then
    if [ "$PM" = apt ] && ! apt_has azure-cli; then
        apt_repo azure-cli https://packages.microsoft.com/keys/microsoft.asc \
            https://packages.microsoft.com/repos/azure-cli "$(ubuntu_codename)" main
    fi
    pkg azure-cli
fi

# aws: AWS CLI v2. Fedora packages it; elsewhere AWS's zip installer.
# https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html
info "aws"
if ! have aws; then
    if [ "$PM" = dnf ]; then
        pkg awscli2
    else
        # Not in apt: official installer, goes to /usr/local/aws-cli
        have unzip || pkg unzip
        tmp=$(mktemp -d)
        run curl -fL https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip -o "$tmp/aws.zip"
        run unzip -q "$tmp/aws.zip" -d "$tmp"
        run sudo "$tmp/aws/install" --update
        rm -rf "$tmp"
    fi
fi

info "Done. By hand: gcloud init; aws configure sso; az login"
