<#
.SYNOPSIS
  Instala OpenPLC Runtime v3 en Windows de forma automatica, dentro de una
  distribucion WSL2 dedicada (Ubuntu 22.04).

.DESCRIPTION
  Pasos:
    1. Verifica / instala WSL2 (puede requerir reiniciar; el script se reanuda solo).
    2. Descarga la imagen oficial de Ubuntu 22.04 para WSL, verifica su SHA256
       y la importa como una distribucion propia ("OpenPLC-v3").
    3. Activa systemd en esa distribucion.
    4. Clona https://github.com/thiagoralves/OpenPLC_v3 y ejecuta ./install.sh linux.
    5. Crea lanzadores (Iniciar / Detener) y accesos directos en el Escritorio.
    6. Arranca el runtime y comprueba que http://localhost:8080 responda.

  Web:  http://localhost:8080   Usuario/clave por defecto: openplc / openplc

  No toca la instalacion de OpenPLC Runtime v4 (C:\OpenPLCRuntime, puerto 8443).

.PARAMETER DistroName
  Nombre de la distribucion WSL que se crea.
.PARAMETER InstallDir
  Carpeta de Windows donde se guardan el disco de la distro y los lanzadores.
.PARAMETER Reinstall
  Elimina la distribucion existente con ese nombre y la crea de nuevo.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\instalar_openplc_v3.ps1
#>
[CmdletBinding()]
param(
    [string]$DistroName = 'OpenPLC-v3',
    [string]$InstallDir = 'C:\OpenPLCv3',
    [switch]$Reinstall
)

$ErrorActionPreference = 'Stop'
$UbuntuBase   = 'https://cloud-images.ubuntu.com/wsl/jammy/current'
$UbuntuTar    = 'ubuntu-jammy-wsl-amd64-ubuntu22.04lts.rootfs.tar.gz'
$OpenPlcRepo  = 'https://github.com/thiagoralves/OpenPLC_v3.git'
$OpenPlcDir   = '/opt/OpenPLC_v3'
$WebUrl       = 'http://localhost:8080/login'
$RunOnceName  = 'InstalarOpenPLCv3'

function Write-Step([string]$msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Write-Ok([string]$msg)   { Write-Host "    OK  $msg" -ForegroundColor Green }
function Write-Warn2([string]$msg){ Write-Host "    !!  $msg" -ForegroundColor Yellow }

# wsl.exe escribe en UTF-16; esto evita los caracteres nulos en la salida.
# Se pasa un arreglo explicito (no argumentos sueltos) para que PowerShell no
# interprete '-d' ni consuma el separador '--'.
# En PowerShell 5.1, '2>&1' sobre un programa nativo convierte cada linea de stderr en un
# ErrorRecord; con $ErrorActionPreference='Stop' eso aborta el script. Por eso aqui se usa
# 'Continue' y las lineas se convierten a texto.
function Invoke-Wsl([string[]]$WslArgs) {
    $prevEnc = [Console]::OutputEncoding
    $prevEap = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        [Console]::OutputEncoding = [Text.Encoding]::Unicode
        $out = & wsl.exe @WslArgs 2>&1 | ForEach-Object { "$_" } |
               Where-Object { $_ -ne 'System.Management.Automation.RemoteException' } | Out-String
        $code = $LASTEXITCODE
    } finally {
        [Console]::OutputEncoding = $prevEnc
        $ErrorActionPreference = $prevEap
    }
    [pscustomobject]@{ Output = ($out -replace "`0", '').Trim(); ExitCode = $code }
}

function Test-WslInstalled {
    $r = Invoke-Wsl @('--status')
    if ($r.ExitCode -ne 0) { return $false }
    # algunas versiones devuelven 0 aunque WSL no este instalado
    return -not ($r.Output -match '(?i)no est.{1,2} instalado|not installed|wsl(\.exe)? --install')
}

function ConvertTo-WslPath([string]$winPath) {
    $full = [IO.Path]::GetFullPath($winPath)
    '/mnt/' + $full.Substring(0, 1).ToLower() + ($full.Substring(2) -replace '\\', '/')
}

function Write-LfFile([string]$path, [string]$content) {
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [IO.File]::WriteAllText($path, ($content -replace "`r`n", "`n"), $utf8NoBom)
}

# ---------------------------------------------------------------------------
# 0. Ejecutar como administrador
# ---------------------------------------------------------------------------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
           ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host 'Se necesitan permisos de administrador. Reabriendo elevado...' -ForegroundColor Yellow
    $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"",
                 '-DistroName', "`"$DistroName`"", '-InstallDir', "`"$InstallDir`"")
    if ($Reinstall) { $argList += '-Reinstall' }
    Start-Process powershell.exe -Verb RunAs -ArgumentList $argList
    exit 0
}

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
$logFile = Join-Path $InstallDir 'instalacion.log'
Start-Transcript -Path $logFile -Append | Out-Null

try {
    Write-Host '=============================================' -ForegroundColor Cyan
    Write-Host ' Instalador automatico de OpenPLC Runtime v3 ' -ForegroundColor Cyan
    Write-Host '=============================================' -ForegroundColor Cyan
    Write-Host "Distro WSL : $DistroName"
    Write-Host "Carpeta    : $InstallDir"
    Write-Host "Registro   : $logFile"

    # -----------------------------------------------------------------------
    # 1. WSL2
    # -----------------------------------------------------------------------
    Write-Step 'Verificando WSL2'
    if (-not (Test-WslInstalled)) {
        Write-Warn2 'WSL no esta instalado. Instalando (wsl --install --no-distribution)...'
        $r = Invoke-Wsl @('--install','--no-distribution')
        Write-Host $r.Output
        if ($r.ExitCode -ne 0) {
            # Respaldo: activar las caracteristicas de Windows directamente
            Write-Warn2 "wsl --install termino con codigo $($r.ExitCode). Activando caracteristicas con DISM..."
            foreach ($feat in 'Microsoft-Windows-Subsystem-Linux', 'VirtualMachinePlatform') {
                & dism.exe /online /enable-feature /featurename:$feat /all /norestart | Out-Host
                # 0 = ok, 3010 = ok pero requiere reinicio
                if ($LASTEXITCODE -notin 0, 3010) { throw "DISM no pudo activar $feat (codigo $LASTEXITCODE)" }
            }
        }
        # Reanudar automaticamente despues del reinicio
        $cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -DistroName `"$DistroName`" -InstallDir `"$InstallDir`""
        Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce' -Name $RunOnceName -Value $cmd
        Write-Host ''
        Write-Host 'WSL quedo instalado pero Windows debe REINICIARSE.' -ForegroundColor Yellow
        Write-Host 'La instalacion de OpenPLC v3 continuara sola al iniciar sesion.' -ForegroundColor Yellow
        $ans = Read-Host 'Reiniciar ahora? (s/n)'
        if ($ans -match '^[sSyY]') { Restart-Computer -Force }
        return
    }
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce' -Name $RunOnceName -ErrorAction SilentlyContinue
    Invoke-Wsl @('--update') | Out-Null
    Invoke-Wsl @('--set-default-version','2') | Out-Null
    Write-Ok 'WSL2 disponible'

    # -----------------------------------------------------------------------
    # 2. Distribucion Ubuntu 22.04 dedicada
    # -----------------------------------------------------------------------
    Write-Step "Preparando la distribucion '$DistroName'"
    $list = (Invoke-Wsl @('--list','--quiet')).Output -split "`r?`n" | ForEach-Object { $_.Trim() }
    $exists = $list -contains $DistroName
    if ($exists -and $Reinstall) {
        Write-Warn2 "Eliminando la distribucion existente '$DistroName' (-Reinstall)"
        Invoke-Wsl @('--unregister',$DistroName) | Out-Null
        $exists = $false
    }
    if (-not $exists) {
        $dlDir  = Join-Path $InstallDir 'descargas'
        $tarWin = Join-Path $dlDir $UbuntuTar
        New-Item -ItemType Directory -Force -Path $dlDir | Out-Null
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

        # El servidor no envia Content-Type: PowerShell 5.1 devuelve bytes, no texto
        $sumsRaw = (Invoke-WebRequest "$UbuntuBase/SHA256SUMS" -UseBasicParsing).Content
        $sums = if ($sumsRaw -is [byte[]]) { [Text.Encoding]::UTF8.GetString($sumsRaw) } else { [string]$sumsRaw }
        $line = ($sums -split "`n") | Where-Object { $_ -match [regex]::Escape($UbuntuTar) } | Select-Object -First 1
        if (-not $line) { throw "No se encontro $UbuntuTar en SHA256SUMS" }
        $expected = ($line -split '\s+')[0].ToLower()

        $needDownload = $true
        if (Test-Path $tarWin) {
            $needDownload = ((Get-FileHash $tarWin -Algorithm SHA256).Hash.ToLower() -ne $expected)
        }
        if ($needDownload) {
            Write-Host "    Descargando Ubuntu 22.04 para WSL (~330 MB)..."
            $ProgressPreference = 'SilentlyContinue'   # acelera Invoke-WebRequest en PS 5.1
            Invoke-WebRequest "$UbuntuBase/$UbuntuTar" -OutFile $tarWin -UseBasicParsing
            $ProgressPreference = 'Continue'
        }
        $actual = (Get-FileHash $tarWin -Algorithm SHA256).Hash.ToLower()
        if ($actual -ne $expected) { throw "SHA256 no coincide para $UbuntuTar (esperado $expected, obtenido $actual)" }
        Write-Ok 'Imagen descargada y verificada (SHA256)'

        $diskDir = Join-Path $InstallDir 'disco'
        New-Item -ItemType Directory -Force -Path $diskDir | Out-Null
        $r = Invoke-Wsl @('--import',$DistroName,$diskDir,$tarWin,'--version','2')
        if ($r.ExitCode -ne 0) { throw "wsl --import fallo: $($r.Output)" }
        Write-Ok "Distribucion '$DistroName' creada"
    } else {
        Write-Ok "La distribucion '$DistroName' ya existe (use -Reinstall para recrearla)"
    }

    # -----------------------------------------------------------------------
    # 3. systemd + usuario root por defecto
    # -----------------------------------------------------------------------
    Write-Step 'Activando systemd en la distribucion'
    $r = Invoke-Wsl @('-d',$DistroName,'-u','root','--','sh','-c',"printf '[boot]\nsystemd=true\n\n[user]\ndefault=root\n' > /etc/wsl.conf")
    if ($r.ExitCode -ne 0) { throw "No se pudo escribir /etc/wsl.conf: $($r.Output)" }
    Invoke-Wsl @('--terminate',$DistroName) | Out-Null
    Start-Sleep -Seconds 3
    $r = Invoke-Wsl @('-d',$DistroName,'-u','root','--','sh','-c','ps -p 1 -o comm=')
    if ($r.Output -match 'systemd') { Write-Ok 'systemd activo' }
    else { Write-Warn2 "systemd no quedo activo (PID 1 = '$($r.Output)'). Se continua igual." }

    # -----------------------------------------------------------------------
    # 4. Instalar OpenPLC v3 dentro de la distro
    # -----------------------------------------------------------------------
    Write-Step 'Instalando OpenPLC v3 (git clone + ./install.sh linux). Puede tardar 10-20 min...'
    $setupSh = @"
#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive
echo '[1/3] Paquetes base'
apt-get update -y
apt-get install -y git sudo ca-certificates
echo '[2/3] Codigo fuente'
if [ ! -d '$OpenPlcDir/.git' ]; then
  git clone --depth 1 '$OpenPlcRepo' '$OpenPlcDir'
else
  git -C '$OpenPlcDir' pull --ff-only || true
fi
cd '$OpenPlcDir'
echo '[3/3] ./install.sh linux'
set +e
./install.sh linux
set -e
if [ ! -x '$OpenPlcDir/start_openplc.sh' ] || [ ! -x '$OpenPlcDir/.venv/bin/python3' ]; then
  echo 'ERROR: la instalacion no genero start_openplc.sh / .venv. Revise $OpenPlcDir/install_log.txt'
  exit 1
fi
if command -v systemctl >/dev/null && [ -f /lib/systemd/system/openplc.service ]; then
  systemctl daemon-reload || true
  systemctl enable openplc || true
fi
echo 'INSTALACION_OPENPLC_OK'
"@
    $setupWin = Join-Path $InstallDir 'setup_openplc.sh'
    Write-LfFile $setupWin $setupSh
    # Se ejecuta en primer plano para ver el progreso en la consola
    & wsl.exe -d $DistroName -u root '--' bash (ConvertTo-WslPath $setupWin)
    if ($LASTEXITCODE -ne 0) {
        throw "La instalacion dentro de WSL fallo (codigo $LASTEXITCODE). Ver $OpenPlcDir/install_log.txt dentro de la distro y $logFile"
    }
    Write-Ok 'OpenPLC v3 instalado en la distro'

    # -----------------------------------------------------------------------
    # 5. Lanzadores y accesos directos
    # -----------------------------------------------------------------------
    Write-Step 'Creando lanzadores'
    $startBat = Join-Path $InstallDir 'Iniciar_OpenPLC_v3.bat'
    $stopBat  = Join-Path $InstallDir 'Detener_OpenPLC_v3.bat'
    $startRunner = Join-Path $InstallDir 'run_openplc.sh'
    Write-LfFile $startRunner @"
#!/bin/bash
# Arranca OpenPLC v3 y deja la ventana mostrando el log (mantiene viva la distro).
if command -v systemctl >/dev/null && systemctl list-unit-files openplc.service >/dev/null 2>&1 && [ "`$(ps -p 1 -o comm=)" = systemd ]; then
  systemctl restart openplc
  echo 'OpenPLC v3 iniciado.  Web: http://localhost:8080  (openplc / openplc)'
  echo 'Cierre esta ventana o use Detener_OpenPLC_v3.bat para detenerlo.'
  exec journalctl -fu openplc -n 30
else
  cd '$OpenPlcDir'
  echo 'OpenPLC v3 iniciado.  Web: http://localhost:8080  (openplc / openplc)'
  exec ./start_openplc.sh
fi
"@
    Set-Content -Path $startBat -Encoding ASCII -Value @"
@echo off
title OpenPLC Runtime v3
echo Iniciando OpenPLC Runtime v3 (WSL: $DistroName)...
wsl.exe -d $DistroName -u root -- bash $(ConvertTo-WslPath $startRunner)
pause
"@
    Set-Content -Path $stopBat -Encoding ASCII -Value @"
@echo off
echo Deteniendo OpenPLC Runtime v3...
wsl.exe --terminate $DistroName
echo Listo.
timeout /t 3 >nul
"@
    $desktop = [Environment]::GetFolderPath('CommonDesktopDirectory')
    $shell = New-Object -ComObject WScript.Shell
    foreach ($pair in @(@('Iniciar OpenPLC v3', $startBat), @('Detener OpenPLC v3', $stopBat))) {
        $lnk = $shell.CreateShortcut((Join-Path $desktop ($pair[0] + '.lnk')))
        $lnk.TargetPath = $pair[1]
        $lnk.WorkingDirectory = $InstallDir
        $lnk.Save()
    }
    Write-Ok "Lanzadores en $InstallDir y accesos directos en el Escritorio"

    # -----------------------------------------------------------------------
    # 6. Primer arranque y verificacion
    # -----------------------------------------------------------------------
    Write-Step 'Arrancando OpenPLC v3 y verificando la pagina web'
    Start-Process -FilePath $startBat -WorkingDirectory $InstallDir
    $ok = $false
    for ($i = 0; $i -lt 30 -and -not $ok; $i++) {
        Start-Sleep -Seconds 3
        try {
            $resp = Invoke-WebRequest $WebUrl -UseBasicParsing -TimeoutSec 5
            if ($resp.StatusCode -eq 200) { $ok = $true }
        } catch { }
    }
    if ($ok) {
        Write-Ok "La pagina responde: $WebUrl"
        Start-Process $WebUrl
    } else {
        Write-Warn2 "No hubo respuesta en $WebUrl tras 90 s. Revise la ventana 'OpenPLC Runtime v3'."
    }

    Write-Host ''
    Write-Host '=============================================' -ForegroundColor Green
    Write-Host ' OpenPLC Runtime v3 instalado'                 -ForegroundColor Green
    Write-Host '=============================================' -ForegroundColor Green
    Write-Host " Web      : http://localhost:8080"
    Write-Host " Usuario  : openplc     Clave: openplc  (cambiela al entrar)"
    Write-Host " Iniciar  : $startBat"
    Write-Host " Detener  : $stopBat"
    Write-Host " Desinstalar: wsl --unregister $DistroName  (y borrar $InstallDir)"
    Write-Host ''
    Write-Host ' Nota: el esclavo Modbus de v3 usa el puerto 502 (dentro de WSL, expuesto en localhost).'
    Write-Host ' Si Factory IO tambien usa 502 en 127.0.0.1, cambie uno de los dos.'
}
catch {
    Write-Host ''
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Registro completo: $logFile" -ForegroundColor Red
}
finally {
    Stop-Transcript | Out-Null
    if ($Host.Name -eq 'ConsoleHost') { Read-Host 'Presione Enter para cerrar' | Out-Null }
}
