function java17 {
    $target = [Environment]::GetEnvironmentVariable("JAVA_17_HOME", "Machine")
    if ($target) {
        $env:JAVA_HOME = $target
        $filteredPath = ($env:Path -split ';') | Where-Object { $_ -and $_ -notmatch "Java\\jdk" }
        $env:Path = "$target\bin;" + ($filteredPath -join ';')
        Write-Host "[✓] Cambiado a Java 17 en esta sesión" -ForegroundColor Cyan
        java -version
    }
}

function java21 {
    $target = [Environment]::GetEnvironmentVariable("JAVA_21_HOME", "Machine")
    if ($target) {
        $env:JAVA_HOME = $target
        $filteredPath = ($env:Path -split ';') | Where-Object { $_ -and $_ -notmatch "Java\\jdk" }
        $env:Path = "$target\bin;" + ($filteredPath -join ';')
        Write-Host "[✓] Cambiado a Java 21 en esta sesión" -ForegroundColor Yellow
        java -version
    }
}

function ver-ram { Get-Process | Group-Object Name | Select-Object Name, Count, @{Name='Total_MB'; Expression={[Math]::Round(($_.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB, 2)}} | Sort-Object Total_MB -Descending | Select-Object -First 10 }

function ver-puertos { Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Select-Object LocalPort, OwningProcess, @{Name='Programa'; Expression={(Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName}} | Sort-Object LocalPort -Unique | Format-Table -AutoSize }

function liberar-puerto { param([int]$Puerto) $conexiones = Get-NetTCPConnection -LocalPort $Puerto -State Listen -ErrorAction SilentlyContinue; if ($conexiones) { $pids = $conexiones.OwningProcess | Select-Object -Unique; foreach ($id in $pids) { if ($id -gt 4) { $proc = Get-Process -Id $id -ErrorAction SilentlyContinue; Write-Host "Cerrando proceso $($proc.ProcessName) (PID: $id) en el puerto $Puerto..." -ForegroundColor Yellow; Stop-Process -Id $id -Force -ErrorAction SilentlyContinue; Write-Host "Puerto $Puerto liberado con exito." -ForegroundColor Green } else { Write-Host "El puerto $Puerto pertenece a un proceso critico del sistema y no se puede cerrar." -ForegroundColor Red } } } else { Write-Host "El puerto $Puerto ya se encuentra libre." -ForegroundColor Cyan } }

# === CONTROL DE DOCKER Y BASES DE DATOS ===
function docker-status {
    Write-Host "`n--- ESTADO DE DOCKER Y CONTENEDORES ---" -ForegroundColor Cyan
    $proc = Get-Process "Docker Desktop" -ErrorAction SilentlyContinue
    if ($proc) {
        Write-Host "Docker Desktop: ACTIVO" -ForegroundColor Green
        docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    } else {
        Write-Host "Docker Desktop: APAGADO" -ForegroundColor Yellow
    }
}

function docker-on {
    Write-Host "Iniciando Docker Desktop..." -ForegroundColor Cyan
    if (!(Get-Process "Docker Desktop" -ErrorAction SilentlyContinue)) {
        Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
        Write-Host "Esperando a que el motor de Docker este listo (puede tardar ~15 seg)..." -ForegroundColor Yellow
        while ($true) {
            docker info > $null 2>&1
            if ($LASTEXITCODE -eq 0) { break }
            Start-Sleep -Seconds 3
        }
    }
    Write-Host "Motor listo. Encendiendo bases de datos..." -ForegroundColor Green
    docker start dev-postgres-srv dev-mysql-srv dev-mongodb-srv
    docker-status
}

function docker-bd {
    param([Parameter(Mandatory=$true)][ValidateSet("postgres","mysql","mongo")][string]$Motor)
    $mapa = @{ "postgres" = "dev-postgres-srv"; "mysql" = "dev-mysql-srv"; "mongo" = "dev-mongodb-srv" }
    $contenedor = $mapa[$Motor]
    Write-Host "Encendiendo solo $contenedor..." -ForegroundColor Cyan
    docker start $contenedor
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}

function docker-off {
    Write-Host "Deteniendo contenedores..." -ForegroundColor Yellow
    $activos = docker ps -q 2>$null
    if ($activos) { docker stop $activos }
    Write-Host "Cerrando Docker Desktop y liberando WSL2..." -ForegroundColor Yellow
    Stop-Process -Name "Docker Desktop", "com.docker.backend" -Force -ErrorAction SilentlyContinue
    wsl --shutdown
    Write-Host "Docker cerrado y memoria liberada con exito." -ForegroundColor Green
}

# === CONTROL DE PODMAN DESKTOP Y MAQUINA VIRTUAL ===
function podman-status {
    Write-Host "`n--- ESTADO DE PODMAN ---" -ForegroundColor Cyan
    $proc = Get-Process "Podman Desktop" -ErrorAction SilentlyContinue
    if ($proc) {
        $ram = [Math]::Round(($proc | Measure-Object WorkingSet64 -Sum).Sum / 1MB, 2)
        Write-Host "Podman Desktop (UI): ACTIVO ($ram MB)" -ForegroundColor Green
    } else {
        Write-Host "Podman Desktop (UI): APAGADO" -ForegroundColor Yellow
    }
    
    if (Get-Command podman -ErrorAction SilentlyContinue) {
        podman machine list
        $running = podman machine list --format "{{.Running}}" 2>$null
        if ($running -match "true") {
            podman ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
        }
    }
}

function podman-on {
    Write-Host "Iniciando entorno Podman..." -ForegroundColor Cyan
    if (Get-Command podman -ErrorAction SilentlyContinue) {
        podman machine start
    }
    $rutaPodman = "$env:LOCALAPPDATA\Programs\podman-desktop\Podman Desktop.exe"
    if (Test-Path $rutaPodman) {
        if (!(Get-Process "Podman Desktop" -ErrorAction SilentlyContinue)) {
            Start-Process $rutaPodman
        }
    }
    podman-status
}

function podman-off {
    Write-Host "Deteniendo contenedores y maquina de Podman..." -ForegroundColor Yellow
    if (Get-Command podman -ErrorAction SilentlyContinue) {
        podman stop --all 2>$null
        podman machine stop 2>$null
    }
    Stop-Process -Name "Podman Desktop" -Force -ErrorAction SilentlyContinue
    Write-Host "Podman cerrado y recursos liberados con exito." -ForegroundColor Green
}

# === CONTROL DE POSTMAN (PRUEBAS DE APIS) ===
function postman-status {
    Write-Host "`n--- ESTADO DE POSTMAN ---" -ForegroundColor Cyan
    $procs = Get-Process "Postman" -ErrorAction SilentlyContinue
    if ($procs) {
        $ram = [Math]::Round(($procs | Measure-Object WorkingSet64 -Sum).Sum / 1MB, 2)
        Write-Host "Postman: ACTIVO ($($procs.Count) procesos | $ram MB RAM)" -ForegroundColor Green
    } else {
        Write-Host "Postman: APAGADO" -ForegroundColor Yellow
    }
}

function postman-on {
    if (Get-Process "Postman" -ErrorAction SilentlyContinue) {
        Write-Host "Postman ya se encuentra abierto." -ForegroundColor Cyan
        postman-status
        return
    }
    $rutaPostman = "$env:LOCALAPPDATA\Postman\Postman.exe"
    if (Test-Path $rutaPostman) {
        Write-Host "Iniciando Postman..." -ForegroundColor Cyan
        Start-Process $rutaPostman
        Start-Sleep -Seconds 3
        postman-status
    } else {
        Write-Host "No se encontro Postman en $rutaPostman. Verifica si usas la extension en VS Code o la version web." -ForegroundColor Yellow
    }
}

function postman-off {
    $procs = Get-Process "Postman" -ErrorAction SilentlyContinue
    if ($procs) {
        Write-Host "Cerrando todos los procesos de Postman..." -ForegroundColor Yellow
        Stop-Process -Name "Postman" -Force -ErrorAction SilentlyContinue
        Write-Host "Postman cerrado y memoria liberada con exito." -ForegroundColor Green
    } else {
        Write-Host "Postman ya se encontraba cerrado." -ForegroundColor Cyan
    }
}
