#!/bin/bash
# =========================================================================
# SCRIPT DE AUTOMATIZACIÓN DE INSTANCIAS - REPOSITORIO OFICIAL MOSCORETAIL
# Asignatura: Infraestructura Cloud I (INY1104)
# =========================================================================
set -e 

# Variables de Red Reales del Laboratorio AWS Academy
VPC_ID="vpc-0d2887fcd89c16d83"
SUBNET_APP_AZ1="subnet-0045aefa60317f286"
SG_APP_ID="sg-096b644273754798f"

# Identificadores de AMIs Reales del Laboratorio
AMI_LINUX="ami-00e801948462f718a"   # Amazon Linux 2023
AMI_WINDOWS="ami-049bbb35740b49f99" # Windows Server 2022 Base

echo "Desplegando Servidor de Aplicación Linux (E-commerce)..."
aws ec2 run-instances \
    --image-id "$AMI_LINUX" \
    --count 1 \
    --instance-type t3.medium \
    --subnet-id "$SUBNET_APP_AZ1" \
    --security-group-ids "$SG_APP_ID" \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=MoscoRetail-App-Linux}]' \
    --query 'Instances[0].InstanceId' --output text

echo "Desplegando Servidor de Gestión de Inventario Windows..."
aws ec2 run-instances \
    --image-id "$AMI_WINDOWS" \
    --count 1 \
    --instance-type t3.medium \
    --subnet-id "$SUBNET_APP_AZ1" \
    --security-group-ids "$SG_APP_ID" \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=MoscoRetail-Inv-Windows}]' \
    --query 'Instances[0].InstanceId' --output text