#!/bin/bash
set -e

# --- Configuration ---
# Add required providers here
PROVIDERS=(
  "kreuzwerker/docker,3.9.0"
  "hashicorp/local,2.5.1"
)

# --- Main Script ---
BASE_DIR="$HOME/.terraform.d/plugins/registry.terraform.io"
OS_ARCH="linux_amd64"

echo "--- Setting up Terraform providers ---"

for provider_info in "${PROVIDERS[@]}"; do
  IFS=, read -r provider_name provider_version <<< "$provider_info"
  
  echo "[*] Processing $provider_name v$provider_version..."
  
  TARGET_DIR="$BASE_DIR/$provider_name/$provider_version/$OS_ARCH"

  if [ -d "$TARGET_DIR" ]; then
    echo "    -> Already installed. Skipping."
  else
    echo "    -> Not found. Installing..."
    
    # Construct Download URL
    if [[ $provider_name == "hashicorp/"* ]]; then
      provider_short_name=$(echo $provider_name | cut -d/ -f2)
      URL="https://releases.hashicorp.com/terraform-provider-${provider_short_name}/${provider_version}/terraform-provider-${provider_short_name}_${provider_version}_${OS_ARCH}.zip"
    else
      # Assuming GitHub releases for community providers
      URL="https://github.com/${provider_name}/terraform-provider-${provider_name##*/}/releases/download/v${provider_version}/terraform-provider-${provider_name##*/}_${provider_version}_${OS_ARCH}.zip"
    fi

    echo "    -> Downloading from $URL"
    TEMP_ZIP="/tmp/tf-provider-$(date +%s).zip"
    wget -q -O "$TEMP_ZIP" "$URL"

    echo "    -> Installing to $TARGET_DIR"
    mkdir -p "$TARGET_DIR"
    unzip -o "$TEMP_ZIP" -d "$TARGET_DIR"
    rm "$TEMP_ZIP"
    echo "    -> Installation complete."
  fi
done

echo "--- Provider setup finished. ---"

