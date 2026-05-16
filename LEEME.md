# mac-sync-bootstrap

Herramienta CLI minimalista para sincronizar aplicaciones de macOS entre varios Mac usando:

- Homebrew
- Homebrew Cask
- Mac App Store mediante `mas`
- iCloud Drive

El proyecto exporta la lista de aplicaciones instaladas desde un Mac, la guarda en iCloud e instala las aplicaciones que faltan en otro Mac sin usar servidores externos.

## Objetivo

`mac-sync-bootstrap` está pensado para bootstrap de máquinas y sincronización repetida entre Mac que comparten el mismo Apple ID.

Objetivos principales:

- Exportar paquetes y aplicaciones instaladas desde un Mac
- Guardar el estado de sincronización en iCloud Drive
- Importar aplicaciones faltantes en otro Mac
- Mantener ejecuciones repetidas seguras e idempotentes

## Requisitos

- macOS
- iCloud Drive activado
- Mismo Apple ID en todos los Mac implicados
- Conexión a Internet para instalar paquetes

`Homebrew` y `mas` los gestiona `install.sh` si no están instalados.

## Ficheros Del Proyecto

### `sync_mac_apps.sh`

Script principal de sincronización.

Comandos soportados:

- `export`: exporta el estado actual de la máquina a iCloud
- `import`: instala lo que existe en iCloud y falta en local
- `sync`: ejecuta primero `import` y después `export`

Qué gestiona:

- Fórmulas de Homebrew
- Casks de Homebrew
- Aplicaciones de Mac App Store desde `mas`

Comportamiento operativo:

- Crea un lockfile para evitar ejecuciones concurrentes
- Escribe logs en un logfile local
- Usa `brew bundle` para sincronizar Brew y Brew Cask
- Usa `mas list` y `mas install` para sincronizar App Store

### `install.sh`

Instalador bootstrap.

Qué hace:

- Copia `sync_mac_apps.sh` a `~/sync_mac_apps.sh`
- Lo marca como ejecutable
- Instala `Homebrew` si falta
- Instala `mas` si falta
- Carga el entorno correcto de `brew` para Apple Silicon e Intel

### `Brewfile.example`

Fichero de referencia para el formato `Brewfile` esperado por `brew bundle`.

Ahora mismo, el `Brewfile` real de trabajo se genera automáticamente con:

```bash
~/sync_mac_apps.sh export
```

### `LICENSE`

Fichero de licencia del proyecto.

## Rutas De Almacenamiento

El script guarda los datos de sincronización en iCloud aquí:

```text
~/Library/Mobile Documents/com~apple~CloudDocs/MacSync/
```

Ficheros generados:

- `Brewfile`
- `appstore_apps.txt`

Ficheros locales de runtime:

- Logfile: `~/Library/Logs/sync_mac_apps.log`
- Lockfile: `/tmp/mac_sync_bootstrap.lock`

## Instalación

Clonar el repositorio:

```bash
git clone https://github.com/your-user/mac-sync-bootstrap.git
```

```bash
cd mac-sync-bootstrap
```

Ejecutar el instalador:

```bash
chmod +x install.sh
```

```bash
./install.sh
```

Después de eso, el comando principal queda disponible en:

```text
~/sync_mac_apps.sh
```

## Flujo Básico

### 1. Mac origen: exportar aplicaciones instaladas

Ejecuta esto en el Mac que ya tiene las aplicaciones que quieres replicar:

```bash
~/sync_mac_apps.sh export
```

Resultado:

- Se genera un `Brewfile` en iCloud
- Se genera un `appstore_apps.txt` en iCloud

### 2. Mac destino: importar aplicaciones faltantes

Ejecuta esto en el otro Mac:

```bash
~/sync_mac_apps.sh import
```

Resultado:

- `brew bundle` instala fórmulas y casks faltantes
- `mas` instala aplicaciones de App Store faltantes
- Las aplicaciones ya existentes no se reinstalan

### 3. Mantener ambos lados actualizados

Ejecuta:

```bash
~/sync_mac_apps.sh sync
```

Esto hace:

1. Importa lo que ya existe en iCloud
2. Exporta el estado local actual de vuelta a iCloud

Útil cuando un Mac actúa con el tiempo tanto como consumidor como fuente de verdad.

## Referencia De Comandos

### `~/sync_mac_apps.sh export`

Exporta el estado actual de la máquina a iCloud.

Úsalo cuando:

- Has instalado nuevos paquetes de Brew
- Has instalado nuevos casks
- Has instalado nuevas aplicaciones de App Store
- Quieres refrescar el estado compartido

### `~/sync_mac_apps.sh import`

Importa el estado compartido desde iCloud a la máquina actual.

Úsalo cuando:

- Estás preparando un Mac nuevo
- Quieres alinear un Mac con otro
- Quieres instalar lo que falta en local

### `~/sync_mac_apps.sh sync`

Ejecuta import seguido de export.

Úsalo cuando:

- Quieres un ciclo de sincronización incremental seguro
- El Mac actual puede tanto recibir como publicar cambios

## Notas

- El proyecto usa `zsh`.
- El script está diseñado para ejecución repetida.
- `brew bundle` ya omite elementos instalados cuando es posible.
- La instalación desde App Store requiere iniciar sesión con el mismo Apple ID.
- El script usa `brctl download` para solicitar los ficheros de iCloud antes del import.

## Mantenedor

- GitHub: [`@usblsb`](https://github.com/usblsb)

## Soporte

- Usa GitHub Issues para reportes de bugs, dudas y peticiones de funcionalidad.

## Licencia

MIT
