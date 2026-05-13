# Guia de Setup - Proyecto NexaCloud

## Estado actual

| Componente | Estado | Detalles |
|-----------|--------|----------|
| EC2 (Web) | Creado | `i-0a4c172da8d3a10e8` |
| Security Group | Creado | `sg-05824530ed13e7d65` |
| App Web | Corriendo | `http://3.92.33.146` |
| SSH | Puerto 2222 | `ssh -i labsuser.pem -p 2222 ec2-user@3.92.33.146` |

## Prerrequisitos

### 1. Instalar herramientas

**AWS CLI:**
```bash
winget install Amazon.AWSCLI
```

**Terraform:**
```bash
winget install Hashicorp.Terraform
```

Despues de instalar, reiniciar la terminal para que los comandos esten disponibles.

### 2. Configurar credenciales de AWS (Learner Lab)

Ir al Learner Lab > **AWS Details** > copiar las credenciales.

```bash
aws configure set aws_access_key_id TU_ACCESS_KEY --profile unal
aws configure set aws_secret_access_key TU_SECRET_KEY --profile unal
aws configure set aws_session_token TU_SESSION_TOKEN --profile unal
aws configure set region us-east-1 --profile unal
```

Verificar que funciona:
```bash
aws sts get-caller-identity --profile unal
```

> **IMPORTANTE:** Las credenciales del Learner Lab expiran cada pocas horas. Cada vez que el lab se reinicie, hay que repetir este paso con las nuevas credenciales.

### 3. Crear tu archivo terraform.tfvars

```bash
cd infra/
cp terraform.tfvars.example terraform.tfvars
```

Editar `terraform.tfvars` con tus datos:
```hcl
aws_profile   = "unal"
aws_region    = "us-east-1"
key_name      = "vockey"
my_ip         = "TU_IP_PUBLICA/32"    # <-- cambiar esto
instance_type = "t2.micro"
company_name  = "NexaCloud"
ssh_port      = 2222
```

Para obtener tu IP publica:
```bash
curl ifconfig.me
```

### 4. Inicializar Terraform

```bash
cd infra/
terraform init
```

## Trabajar con infraestructura existente

Si la infraestructura ya fue creada por otro compañero, debes **importar** los recursos existentes (NO hacer `terraform apply` desde cero):

```bash
terraform import aws_security_group.nexacloud_sg sg-05824530ed13e7d65
terraform import aws_instance.nexacloud_web i-0a4c172da8d3a10e8
```

Luego verifica que todo coincide:
```bash
terraform plan
```

## Agregar tu IP para acceso SSH

Si necesitas conectarte por SSH desde tu computadora, agrega tu IP al Security Group:

```bash
aws ec2 authorize-security-group-ingress \
  --group-id sg-05824530ed13e7d65 \
  --protocol tcp --port 2222 \
  --cidr TU_IP/32 \
  --profile unal
```

## Comandos utiles

### Terraform

| Comando | Que hace |
|---------|----------|
| `terraform init` | Inicializa el proyecto y descarga proveedores |
| `terraform plan` | Muestra que cambios se van a hacer (preview) |
| `terraform apply` | Crea/modifica la infraestructura |
| `terraform destroy` | Elimina toda la infraestructura (para no gastar plata) |
| `terraform output` | Muestra los valores de salida (IP, URL, etc.) |

### SSH al servidor

```bash
ssh -i labsuser.pem -p 2222 ec2-user@3.92.33.146
```

### Dentro del servidor

| Comando | Que hace |
|---------|----------|
| `pm2 status` | Ver si la app esta corriendo |
| `pm2 logs` | Ver logs de la app |
| `pm2 restart nexacloud` | Reiniciar la app |
| `sudo systemctl status nginx` | Ver estado de Nginx |
| `sudo tail -f /var/log/cloud-init-output.log` | Ver log de instalacion |
| `cat ~/app/.env` | Ver variables de entorno |

## Estructura de archivos Terraform

```
infra/
├── provider.tf              # Configura AWS como proveedor (perfil "unal")
├── variables.tf             # Variables parametrizables
├── ec2.tf                   # Security Group + instancia EC2
├── user_data.sh             # Script de bootstrap (se ejecuta al crear EC2)
├── outputs.tf               # Muestra IP, URL y comando SSH
├── terraform.tfvars         # Tus valores reales (NO subir a git)
└── terraform.tfvars.example # Ejemplo para compartir
```

## Archivos que NO se deben subir a git

- `terraform.tfvars` (contiene tu IP)
- `*.tfstate` y `*.tfstate.backup` (estado de Terraform)
- `.terraform/` (cache de proveedores)
- `labsuser.pem` (llave privada SSH)
- `.env` (credenciales)

## Componentes del proyecto

| # | Componente | Servicios AWS | Estado |
|---|-----------|---------------|--------|
| 1 | Web Page | EC2, SSH | Completado |
| 2 | Base de Datos | RDS, Security Groups, VPC | Pendiente |
| 3 | Imagenes Bucket | S3, Lambda, API Gateway | Pendiente |
| 4 | Lambda Function | Lambda, API Gateway | Pendiente |
| 5 | Monitoreo y Alertas | CloudWatch, SNS | Pendiente |
| 6 | Balanceador de Carga | ELB, EC2 | Pendiente |
