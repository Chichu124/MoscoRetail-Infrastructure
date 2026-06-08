#!/bin/bash
# ============================================================
# SCRIPT DE RESPALDO DE AMIs - MOSCORETAIL (FASE 3)
# Crea AMIs de las instancias Linux y Windows y las copia
# automáticamente a la región de DR.
# Asignatura: Infraestructura Cloud I (INY1104)
# ============================================================

set -euo pipefail

# Regiones
SOURCE_REGION="sa-east-1"   # Región principal (Cono Sur)
DR_REGION="us-east-1"       # Región de recuperación ante desastres

# Opcional: perfil de AWS CLI (comentar si usas el default)
AWS_PROFILE="default"

# Tags / nombres de las instancias a respaldar
TAG_KEY="Name"
LINUX_NAME="MoscoRetail-App-Linux"
WINDOWS_NAME="MoscoRetail-Inv-Windows"

# Sufijo de fecha para los nombres de las AMIs
DATE_SUFFIX="$(date +%Y%m%d-%H%M)"

aws_cli() {
  aws --region "$SOURCE_REGION" --profile "$AWS_PROFILE" "$@"
}

aws_cli_dr() {
  aws --region "$DR_REGION" --profile "$AWS_PROFILE" "$@"
}

create_and_copy_ami() {
  local instance_name="$1"

  echo "Buscando instancia con tag $TAG_KEY=$instance_name en $SOURCE_REGION..."
  local instance_id
  instance_id=$(aws_cli ec2 describe-instances \
    --filters "Name=tag:${TAG_KEY},Values=${instance_name}" "Name=instance-state-name,Values=running,stopped" \
    --query 'Reservations[0].Instances[0].InstanceId' \
    --output text)

  if [[ -z "$instance_id" || "$instance_id" == "None" ]]; then
    echo "ERROR: No se encontró instancia para ${instance_name}. Abortando."
    return 1
  fi

  local ami_name="${instance_name}-${DATE_SUFFIX}"

  echo "Creando AMI en $SOURCE_REGION para instancia ${instance_id} (${instance_name})..."
  local ami_id
  ami_id=$(aws_cli ec2 create-image \
    --instance-id "$instance_id" \
    --name "$ami_name" \
    --no-reboot \
    --query 'ImageId' \
    --output text)

  echo "AMI creada: ${ami_id} (${ami_name})"

  local dr_ami_name="${ami_name}-DR"

  echo "Copiando AMI ${ami_id} a región de DR ${DR_REGION}..."
  local dr_ami_id
  dr_ami_id=$(aws_cli_dr ec2 copy-image \
    --source-region "$SOURCE_REGION" \
    --source-image-id "$ami_id" \
    --name "$dr_ami_name" \
    --query 'ImageId' \
    --output text)

  echo "Copia en DR creada: ${dr_ami_id} (${dr_ami_name})"
  echo "-------------------------------------------------"
}

echo "=== INICIO RESPALDO AUTOMATIZADO DE AMIs ==="
create_and_copy_ami "$LINUX_NAME"
create_and_copy_ami "$WINDOWS_NAME"
echo "=== PROCESO COMPLETADO ==="