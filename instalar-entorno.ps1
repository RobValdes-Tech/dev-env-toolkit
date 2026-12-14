Write-Host "=== INSTALANDO ENTORNO DE DESARROLLO POWERSHELL + WSL2 ===" -ForegroundColor Cyan

# Habilitar ejecucion de scripts
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force

# Crear carpeta de perfil si no existe y copiar archivo
$dirPerfil = Split-Path -Parent $PROFILE
if (!(Test-Path $dirPerfil)) { New-Item -ItemType Directory -Path $dirPerfil -Force | Out-Null }
Copy-Item -Path ".\Microsoft.PowerShell_profile.ps1" -Destination $PROFILE -Force
Write-Host "[OK] Perfil de PowerShell instalado en: $PROFILE" -ForegroundColor Green

# Copiar .wslconfig a la raiz del usuario
if (Test-Path ".\.wslconfig") {
    Copy-Item -Path ".\.wslconfig" -Destination "$env:USERPROFILE\.wslconfig" -Force
    Write-Host "[OK] Archivo .wslconfig copiado a: $env:USERPROFILE\.wslconfig" -ForegroundColor Green
}

# Si se ejecuta como Administrador, aplicar tambien al perfil global y exclusiones de Defender
$esAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($esAdmin) {
    Copy-Item -Path $PROFILE -Destination $PROFILE.AllUsersCurrentHost -Force
    Add-MpPreference -ExclusionPath "$env:USERPROFILE\Proyectos" -ErrorAction SilentlyContinue
    Add-MpPreference -ExclusionPath "$env:USERPROFILE\.m2" -ErrorAction SilentlyContinue
    Add-MpPreference -ExclusionPath "$env:USERPROFILE\.gradle" -ErrorAction SilentlyContinue
    Add-MpPreference -ExclusionPath "$env:USERPROFILE\.quarkus" -ErrorAction SilentlyContinue
    Add-MpPreference -ExclusionProcess "java.exe" -ErrorAction SilentlyContinue
    Write-Host "[OK] Perfil global y exclusiones de Windows Defender aplicadas." -ForegroundColor Green
} else {
    Write-Host "[AVISO] Ejecuta como Administrador si deseas aplicar exclusiones de Defender y perfil global." -ForegroundColor Yellow
}

. $PROFILE
Write-Host "Instalacion completada. Prueba escribir: ver-ram" -ForegroundColor Cyan
