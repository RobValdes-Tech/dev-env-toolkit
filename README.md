# 🛠️ Dev Environment Toolkit (Windows + WSL2 + Docker/Podman + Quarkus)

Colección personal de utilidades, perfiles de **PowerShell**, configuración de memoria para **WSL2** y scripts de automatización para diagnosticar, optimizar y controlar entornos locales de desarrollo Java/Quarkus, contenedores y herramientas de API.

---

## 📦 Contenido del Repositorio

* **`Microsoft.PowerShell_profile.ps1`**: Perfil personalizado de PowerShell con 12 funciones integradas para monitoreo de recursos, control de puertos y encendido/apagado de servicios.
* **`.wslconfig`**: Archivo de configuración global para limitar el consumo máximo de RAM y núcleos de CPU de WSL2, evitando saturación en equipos de 16 GB.
* **`instalar-entorno.ps1`**: Script automatizado para desplegar esta configuración en una nueva laptop con Windows 10/11 en segundos.

---

## 🚀 Instalación en una Nueva Laptop

1. Clona este repositorio en tu carpeta de proyectos:
   ```powershell
   git clone https://github.com
   cd dev-env-toolkit
   ```
2. Abre **PowerShell como Administrador** (recomendado para aplicar también las exclusiones de Windows Defender) y ejecuta el instalador:
   ```powershell
   Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
   .\instalar-entorno.ps1
   ```
3. *(Opcional)* Si se copió el archivo `.wslconfig`, reinicia WSL2 para aplicar los límites de memoria:
   ```powershell
   wsl --shutdown
   ```

---

## ⚡ Comandos Disponibles en PowerShell

### 1. Diagnóstico de Memoria y Puertos

| Comando | Descripción |
| :--- | :--- |
| `ver-ram` | Agrupa y suma el Top 10 de aplicaciones que más memoria RAM consumen en MB. |
| `ver-puertos` | Lista en orden los puertos TCP en escucha (`Listen`), su PID y el proceso dueño. |
| `liberar-puerto <puerto>` | Detiene de forma segura cualquier proceso no crítico que bloquee un puerto (ej. `liberar-puerto 8080`). |

### 2. Control de Docker y Bases de Datos

| Comando | Descripción |
| :--- | :--- |
| `docker-status` | Muestra si Docker Desktop está activo y lista el estado y puertos de los contenedores. |
| `docker-on` | Inicia Docker Desktop, espera a que el motor esté listo y enciende los contenedores de BD (`dev-postgres-srv`, `dev-mysql-srv`, `dev-mongodb-srv`). |
| `docker-bd <motor>` | Enciende únicamente una base de datos específica (`postgres`, `mysql` o `mongo`) para ahorrar RAM. |
| `docker-off` | Detiene todos los contenedores, cierra Docker Desktop y apaga WSL2 (`wsl --shutdown`). |

### 3. Control de Podman Desktop

| Comando | Descripción |
| :--- | :--- |
| `podman-status` | Verifica el consumo en MB de `Podman Desktop` y el estado de `podman-machine-default`. |
| `podman-on` | Arranca la máquina virtual de Podman y abre su interfaz gráfica. |
| `podman-off` | Detiene contenedores, apaga `podman-machine-default` y cierra `Podman Desktop` liberando memoria y el puerto `44000`. |

### 4. Control de Postman

| Comando | Descripción |
| :--- | :--- |
| `postman-status` | Muestra si Postman está activo, procesos abiertos y consumo total de RAM. |
| `postman-on` | Abre la aplicación de escritorio de Postman. |
| `postman-off` | Cierra todos los procesos residuales de Postman para liberar memoria al instante. |

---

## 🛡️ Exclusiones de Seguridad (Windows Defender)
Al ejecutar `instalar-entorno.ps1` como Administrador, se excluyen automáticamente del escaneo en tiempo real (`MsMpEng`) las rutas críticas de compilación (`Proyectos`, `.m2`, `.gradle`, `.quarkus`) y el proceso `java.exe` para maximizar la velocidad de arranque y compilación en **Quarkus** y **Maven**.

# Inicializar Git y preparar commit
git init
git add .
git commit -m "feat: agregar toolkit completo de monitoreo PowerShell, wslconfig, instalador y README"
git branch -M main
'@