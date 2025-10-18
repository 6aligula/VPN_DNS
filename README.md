# WireGuard VPN en GCP

Despliegue automático de servidor VPN WireGuard en Google Cloud Platform.

## Características

- **Zona**: us-central1-a (Iowa, USA - zona más barata)
- **Máquina**: e2-micro (capa gratuita elegible)
- **SO**: Ubuntu 22.04 LTS
- **VPN**: WireGuard con interfaz web (wg-easy)

## Requisitos previos

1. Estar autenticado en GCP: `gcloud auth application-default login`
2. Tener Terraform instalado
3. Conocer tu Project ID de GCP

## Despliegue

1. **Crear archivo de variables**:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

2. **Editar terraform.tfvars** con tu Project ID:
   ```
   project_id = "tu-project-id"
   ```

3. **Inicializar Terraform**:
   ```bash
   terraform init
   ```

4. **Desplegar**:
   ```bash
   terraform apply
   ```

5. **Obtener la IP pública**:
   ```bash
   terraform output external_ip
   ```

## Acceso a la VPN

1. **Interfaz Web**: 
   - URL: `http://<IP_PUBLICA>:51821`
   - Password: `superpass` (cámbialo en docker-compose.yml)

2. **Crear cliente para móvil**:
   - Accede a la interfaz web
   - Click en "New Client"
   - Escanea el código QR con la app WireGuard en tu móvil

## Apps móviles

- **Android**: [WireGuard en Play Store](https://play.google.com/store/apps/details?id=com.wireguard.android)
- **iOS**: [WireGuard en App Store](https://apps.apple.com/app/wireguard/id1441195209)

## Gestión

### Ver logs del contenedor
```bash
gcloud compute ssh wireguard-vpn-server --zone=us-central1-a
docker logs wg-easy
```

### Reiniciar VPN
```bash
gcloud compute ssh wireguard-vpn-server --zone=us-central1-a
cd /opt/wireguard
docker compose restart
```

### Destruir infraestructura
```bash
terraform destroy
```

## Costos estimados

- **e2-micro**: ~$7-8/mes (o gratis en capa gratuita de GCP)
- **IP pública**: ~$3/mes
- **Disco 10GB**: ~$0.40/mes

**Total**: ~$10-11/mes (o ~$3-4/mes con capa gratuita)

## Seguridad

⚠️ **Importante**: Cambia la contraseña por defecto en `startup-script.sh` antes de desplegar:
```bash
- PASSWORD=superpass
```

## Puertos

- **51820/UDP**: WireGuard VPN
- **51821/TCP**: Interfaz web de administración
